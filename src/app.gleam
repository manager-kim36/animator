//// Animator -- an application for program-generated drawings.

import builtins
import data
import drawing
import editor
import errors
import examples
import gleam/dynamic/decode
import gleam/float
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import lustre
import lustre/attribute as attr
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event
import parser
import place
import render
import shape.{type Path}

/// Your app's public address, once you've deployed it in Problem 13, such as
/// "https://your-username.github.io/animator/".
pub const public_url = ""

/// Set to True if you would like your app's URL included in the course gallery.
pub const include_app_in_gallery = False

/// A link to your video from Problem 14, which anyone with the link can watch.
pub const video_url = ""

/// Set to True if you would like your video included in the course gallery.
pub const include_video_in_gallery = False

const default_code =
  "fn draw(shape_slider: Int) -> List(Path) {\n  [Path(Line(Point(0, 0), Point(100, 100)), 0, 10, 2)]\n}\n"

// Select value that asks for a name instead of opening a saved drawing.
// prompt_drawing_name never returns this, so it can't collide with a real name.
const new_drawing = "__new_drawing__"

// shape_slider is a whole number in [0, 100], the range draw functions expect.
const shape_min = "0"

const shape_max = "100"

// Speed is a multiple of normal. The left end plays backward; the right end is
// faster than normal (1.0), which is where the canvas starts.
const speed_min = "-2"

const speed_max = "3"

const speed_start = 1.0

// Stroke colours the app assigns, cycling when a drawing has more paths than
// colours. They match the editor palette so lines stay visible on the dark canvas.
const path_colors = [
  "#e8d8b0", "#89ddff", "#c792ea", "#c3e88d", "#f78c6c", "#82aaff", "#ffcb6b",
]

fn path_color(index: Int) -> String {
  let count = list.length(path_colors)
  let at = case int.modulo(index, count) {
    Ok(n) -> n
    Error(_) -> 0
  }
  case list.drop(path_colors, at) {
    [color, ..] -> color
    [] -> "#e8d8b0"
  }
}

// Convert every path and replace the canvas drawing. An empty list clears it.
// Called on every edit, including one that draws nothing or hasn't changed.
fn show_drawing(paths: List(Path)) -> Nil {
  render.set_drawing(
    list.index_map(paths, fn(path, index) {
      render.render_path(path, path_color(index))
    }),
  )
}

// ── Model ──────────────────────────────────────────────────────────────────────

pub type Model {
  Model(
    // The code in the editor.
    source: String,
    // Whether the code editor is shown.
    code_open: Bool,
    // A human-readable error, or "" when the drawing evaluated.
    output: String,
    // The Int passed to draw. Starts at the shape slider's left end.
    shape_slider: Int,
    // The animation rate last sent to render.set_speed. 1.0 is normal.
    speed: Float,
    // Saved drawings, name then source, in menu order.
    drawings: List(#(String, String)),
    // The name of the drawing open in the editor.
    drawing_name: String,
    // The shape tool armed for the next click on the board.
    tool: Option(place.Tool),
  )
}

pub type Msg {
  SetCode(String)
  SetShape(String)
  SetSpeed(String)

  // Layout controls
  ToggleCode

  // Open a saved library (from localStorage, or the examples when there is none).
  Restore(List(#(String, String)), String)
  // The menu chose a drawing name, or the new-drawing option.
  SelectDrawing(String)
  // prompt_drawing_name returned a name (already trimmed; "" is ignored).
  AddDrawing(String)

  // Arm a shape tool. Choosing the armed tool puts it away.
  SelectTool(place.Tool)
  // A click on the board: canvas pixels, then the canvas element's CSS size.
  // Placing writes drawing source and evaluates it; it does not draw a second way.
  PlaceShape(Float, Float, Float, Float)
}

// ── Init ───────────────────────────────────────────────────────────────────────

// The library a browser with nothing saved starts from: the examples, opened
// on the first one. A new drawing starts from default_code instead.
fn starter_library() -> #(List(#(String, String)), String, String) {
  case examples.all {
    [#(name, source), ..] as drawings -> #(drawings, name, source)
    [] -> #([#("draw", default_code)], "draw", default_code)
  }
}

pub fn init(_flags: Nil) -> #(Model, Effect(Msg)) {
  let #(drawings, drawing_name, source) = starter_library()
  #(
    Model(
      source:,
      code_open: True,
      output: "",
      shape_slider: 0,
      speed: speed_start,
      drawings:,
      drawing_name:,
      tool: None,
    ),
    // Load the saved library before the first paint. Effects run first, so a
    // reload opens the stored drawing rather than flashing the examples.
    effect.from(fn(dispatch) {
      let #(drawings, drawing_name) = case data.load_library() {
        Ok(library) -> library
        Error(_) -> #(drawings, drawing_name)
      }
      dispatch(Restore(drawings, drawing_name))
    }),
  )
}

// Parse and evaluate a draw function at the given shape-slider value, returning
// the rendered paths on success, or a human-readable message on failure.
fn run_source(shape_slider: Int, source: String) -> Result(List(Path), String) {
  case parser.parse_program(source, builtins.global_frame()) {
    Error(msg) -> Error(msg)
    Ok(program) ->
      drawing.try_draw(shape_slider, program)
      // Convert Error(EvalError) to Error(String) with a useful error message.
      |> result.map_error(errors.error_message)
  }
}

// ── Update ─────────────────────────────────────────────────────────────────────

pub fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
  case msg {
    ToggleCode -> #(Model(..model, code_open: !model.code_open), effect.none())

    // After each keystroke in the editor, evaluate user code and animate it.
    // set_drawing runs on every edit, even when the list is empty or unchanged.
    // The current shape slider is what draw receives. Speed is left alone.
    // The keystroke is also the open drawing's new source, saved immediately
    // so closing the page loses nothing.
    SetCode(text) -> {
      let drawings = list.key_set(model.drawings, model.drawing_name, text)
      let #(updated, draw_effect) =
        draw_edited(Model(..model, drawings:), model.shape_slider, text)
      #(
        updated,
        effect.batch([
          draw_effect,
          effect.from(fn(_) {
            data.save_library(drawings, updated.drawing_name)
          }),
        ]),
      )
    }

    Restore(drawings, name) -> open_known(model, drawings, name)

    SelectDrawing(name) ->
      case name == new_drawing {
        True -> #(
          model,
          effect.from(fn(dispatch) {
            // "" means the user cancelled or left the prompt blank.
            case string.trim(data.prompt_drawing_name()) {
              "" -> Nil
              name -> dispatch(AddDrawing(name))
            }
          }),
        )
        False ->
          case name == model.drawing_name {
            True -> #(model, effect.none())
            False -> open_known(model, model.drawings, name)
          }
      }

    AddDrawing(name) ->
      case name == "" || name == new_drawing {
        True -> #(model, effect.none())
        False ->
          case list.key_find(model.drawings, name) {
            // The name is already saved: open that drawing, don't replace it.
            Ok(_) ->
              case name == model.drawing_name {
                True -> #(model, effect.none())
                False -> open_known(model, model.drawings, name)
              }
            Error(_) ->
              open_known(
                model,
                list.append(model.drawings, [#(name, default_code)]),
                name,
              )
          }
      }

    // Moving the shape slider re-runs draw. It does not call set_speed.
    SetShape(text) ->
      case int.parse(text) {
        Ok(shape_slider) -> draw_edited(model, shape_slider, model.source)
        Error(_) -> #(model, effect.none())
      }

    // Moving the speed slider only changes the rate. It does not redraw.
    SetSpeed(text) ->
      case parse_rate(text) {
        Ok(rate) -> #(
          Model(..model, speed: rate),
          effect.from(fn(_) { render.set_speed(rate) }),
        )
        Error(_) -> #(model, effect.none())
      }

    SelectTool(tool) -> #(
      Model(..model, tool: case model.tool {
        Some(current) ->
          case current == tool {
            True -> None
            False -> Some(tool)
          }
        None -> Some(tool)
      }),
      effect.none(),
    )

    // A click places the armed shape by inserting Path lines into the editor
    // source, then evaluating that source the same way a keystroke does.
    PlaceShape(px, py, width, height) ->
      case model.tool, place.world_point(px, py, width, height) {
        Some(tool), Ok(#(x, y)) -> place_shape(model, tool, x, y)
        _, _ -> #(model, effect.none())
      }
  }
}

// Write the shape into the open drawing and play the result from the start.
// mount is what puts the text in the editor; SetCode is what evaluates it.
fn place_shape(
  model: Model,
  tool: place.Tool,
  x: Int,
  y: Int,
) -> #(Model, Effect(Msg)) {
  let source = place.insert(model.source, default_code, tool, x, y)
  #(
    model,
    effect.batch([
      editor.mount(source, SetCode),
      effect.from(fn(dispatch) { dispatch(SetCode(source)) }),
      effect.from(fn(_) { render.reset_clock() }),
    ]),
  )
}

// A range input reports whole numbers without a decimal point ("-2", "3").
// gleam float.parse only accepts a point ("-2.0"), so try an Int too.
fn parse_rate(text: String) -> Result(Float, Nil) {
  case float.parse(text) {
    Ok(rate) -> Ok(rate)
    Error(_) ->
      case int.parse(text) {
        Ok(n) -> Ok(int.to_float(n))
        Error(_) -> Error(Nil)
      }
  }
}

// Open `name` from `drawings`: put its source in the editor, animate it from
// the start, and remember it as the drawing a reload should reopen. An unknown
// name opens the first drawing instead, so the editor is never left unmounted.
fn open_known(
  model: Model,
  drawings: List(#(String, String)),
  name: String,
) -> #(Model, Effect(Msg)) {
  let name = case list.key_find(drawings, name) {
    Ok(_) -> name
    Error(_) ->
      case drawings {
        [#(first, _), ..] -> first
        [] -> name
      }
  }
  case list.key_find(drawings, name) {
    Error(_) -> open_known(model, examples.all, starter_name())
    Ok(source) -> #(
      Model(..model, drawings:, drawing_name: name, source:),
      effect.batch([
        // Mounting replaces the editor text. It does not animate; SetCode does.
        editor.mount(source, SetCode),
        effect.from(fn(dispatch) { dispatch(SetCode(source)) }),
        // A different drawing plays from the beginning. Edits don't: SetCode
        // alone leaves the clock where the shape slider last had it.
        effect.from(fn(_) { render.reset_clock() }),
        effect.from(fn(_) { data.save_library(drawings, name) }),
      ]),
    )
  }
}

fn starter_name() -> String {
  let #(_, name, _) = starter_library()
  name
}

// Evaluate source at shape_slider and replace the canvas drawing. Speed stays
// whatever the speed slider last set.
fn draw_edited(
  model: Model,
  shape_slider: Int,
  source: String,
) -> #(Model, Effect(Msg)) {
  case run_source(shape_slider, source) {
    Ok(paths) -> #(
      Model(..model, output: "", source: source, shape_slider: shape_slider),
      effect.from(fn(_) { show_drawing(paths) }),
    )
    Error(message) -> #(
      Model(
        ..model,
        output: message,
        source: source,
        shape_slider: shape_slider,
      ),
      effect.from(fn(_) { render.set_drawing([]) }),
    )
  }
}

// ── View ──────────────────────────────────────────────────────────────────
//
// Two side-by-side panes: the code editor on the left and its rendered output on
// the right. The code column can be hidden to expand the right pane.

pub fn view(model: Model) -> Element(Msg) {
  let app_class = case model.code_open {
    True -> "app"
    False -> "app code-hidden"
  }
  // The code column still exists even when hidden (CSS collapses it) so the
  // mounted CodeMirror editor keeps its state across show/hide.
  html.div([attr.class(app_class)], [
    html.div([attr.class("code-col")], [
      editor.view_panel(view_drawing_menu(model), ToggleCode),
    ]),
    view_anim(model),
  ])
}

fn view_anim(model: Model) -> Element(Msg) {
  html.div([attr.class("canvas-area")], [
    view_reveal_code(model),
    view_canvas(model),
    view_error(model),
    view_controls(model),
  ])
}

// The drawings in the library, then an option that asks for a new name.
// Options start as examples.all until the user adds one or a reload restores
// a saved library.
fn view_drawing_menu(model: Model) -> Element(Msg) {
  html.select(
    [
      attr.class("drawing-select"),
      attr.attribute("data-test-id", "drawing-select"),
      attr.value(model.drawing_name),
      event.on_change(SelectDrawing),
    ],
    list.append(
      list.map(model.drawings, fn(drawing) {
        let #(name, _source) = drawing
        html.option(
          [attr.value(name), attr.selected(name == model.drawing_name)],
          name,
        )
      }),
      [
        html.option([attr.value(new_drawing)], "new drawing"),
      ],
    ),
  )
}

// canvas.mjs looks up this id; .canvas sizes the square in animator.css.
// A click is a placement only while a shape tool is armed.
fn view_canvas(model: Model) -> Element(Msg) {
  let class = case model.tool {
    Some(_) -> "canvas placing"
    None -> "canvas"
  }
  let title = case model.tool {
    Some(tool) -> "Click to place a " <> place.label(tool)
    None -> "Choose a shape, then click the board"
  }
  html.canvas([
    attr.id("animation-canvas"),
    attr.class(class),
    attr.attribute("title", title),
    on_board_click(),
  ])
}

fn on_board_click() -> attr.Attribute(Msg) {
  event.on("click", {
    use x <- decode.field("offsetX", decode.float)
    use y <- decode.field("offsetY", decode.float)
    use width <- decode.subfield(["target", "clientWidth"], decode.float)
    use height <- decode.subfield(["target", "clientHeight"], decode.float)
    decode.success(PlaceShape(x, y, width, height))
  })
}

fn view_controls(model: Model) -> Element(Msg) {
  html.div([attr.class("controls")], [
    view_shape_tools(model),
    html.div([attr.class("sliders")], [
      range_slider(
        "shape",
        "shape-slider",
        shape_min,
        shape_max,
        "1",
        int.to_string(model.shape_slider),
        SetShape,
      ),
      range_slider(
        "speed",
        "speed-slider",
        speed_min,
        speed_max,
        "0.1",
        float.to_string(model.speed),
        SetSpeed,
      ),
    ]),
  ])
}

fn view_shape_tools(model: Model) -> Element(Msg) {
  html.div(
    [
      attr.class("shape-tools"),
      attr.attribute("role", "toolbar"),
      attr.attribute("aria-label", "Shapes"),
      attr.attribute("data-test-id", "shape-tools"),
    ],
    list.append(
      [html.span([attr.class("shape-tools-label")], [html.text("place")])],
      list.map(place.tools(), fn(tool) { view_shape_tool(model, tool) }),
    ),
  )
}

fn view_shape_tool(model: Model, tool: place.Tool) -> Element(Msg) {
  let selected = case model.tool {
    Some(current) -> current == tool
    None -> False
  }
  let pressed = case selected {
    True -> "true"
    False -> "false"
  }
  html.button(
    [
      attr.type_("button"),
      attr.classes([#("shape-tool", True), #("selected", selected)]),
      attr.attribute("data-test-id", "shape-tool-" <> place.label(tool)),
      attr.attribute("title", place.hint(tool)),
      attr.attribute("aria-pressed", pressed),
      event.on_click(SelectTool(tool)),
    ],
    [html.text(place.label(tool))],
  )
}

fn range_slider(
  label: String,
  test_id: String,
  min: String,
  max: String,
  step: String,
  value: String,
  on_input: fn(String) -> Msg,
) -> Element(Msg) {
  html.label([attr.class("control")], [
    html.span([attr.class("control-label")], [html.text(label)]),
    html.input([
      attr.type_("range"),
      attr.min(min),
      attr.max(max),
      attr.step(step),
      attr.value(value),
      attr.attribute("data-test-id", test_id),
      event.on_input(on_input),
      event.on_change(on_input),
    ]),
    html.span([attr.class("control-value")], [html.text(value)]),
  ])
}

// Shown only when evaluation failed, over the canvas, so a good drawing is
// just the animation.
fn view_error(model: Model) -> Element(Msg) {
  case model.output {
    "" -> element.none()
    message -> html.pre([attr.class("canvas-error")], [html.text(message)])
  }
}

// The button that brings the code column back, overlaid on the top-left of the
// right pane. Nothing is rendered while the column is already showing (its own
// header holds the button that hides it).
fn view_reveal_code(model: Model) -> Element(Msg) {
  case model.code_open {
    True -> element.none()
    False ->
      html.button(
        [
          attr.class("icon-btn reveal-code"),
          attr.attribute("title", "Show code"),
          event.on_click(ToggleCode),
        ],
        [html.text("⟩")],
      )
  }
}

// ── Main ───────────────────────────────────────────────────────────────────────

pub fn main() -> Nil {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}
