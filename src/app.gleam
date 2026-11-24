//// Animator -- an application for program-generated drawings.

import builtins
import drawing
import editor
import errors
import gleam/float
import gleam/int
import gleam/list
import gleam/result
import lustre
import lustre/attribute as attr
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event
import parser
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

const default_code = "fn draw(shape_slider: Int) -> List(Path) {\n  [Path(Line(Point(0, 0), Point(100, 100)), 0, 10, 2)]\n}\n"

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
  )
}

pub type Msg {
  SetCode(String)
  SetShape(String)
  SetSpeed(String)

  // Layout controls
  ToggleCode
}

// ── Init ───────────────────────────────────────────────────────────────────────

pub fn init(_flags: Nil) -> #(Model, Effect(Msg)) {
  #(
    Model(
      source: "",
      code_open: True,
      output: "",
      shape_slider: 0,
      speed: speed_start,
    ),
    // Effects that happen automatically at the start go here.
    effect.batch([
      editor.mount(default_code, SetCode),
      effect.from(fn(dispatch) { dispatch(SetCode(default_code)) }),
    ]),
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
    SetCode(text) -> draw_edited(model, model.shape_slider, text)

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
  }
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

// Evaluate source at shape_slider and replace the canvas drawing. Speed stays
// whatever the speed slider last set.
fn draw_edited(
  model: Model,
  shape_slider: Int,
  source: String,
) -> #(Model, Effect(Msg)) {
  case run_source(shape_slider, source) {
    Ok(paths) -> #(
      Model(
        ..model,
        output: "",
        source: source,
        shape_slider: shape_slider,
      ),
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
      editor.view_panel(ToggleCode),
    ]),
    view_anim(model),
  ])
}

fn view_anim(model: Model) -> Element(Msg) {
  html.div([attr.class("canvas-area")], [
    view_reveal_code(model),
    // canvas.mjs looks up this id; .canvas sizes the square in animator.css.
    html.canvas([attr.id("animation-canvas"), attr.class("canvas")]),
    view_error(model),
    view_controls(model),
  ])
}

fn view_controls(model: Model) -> Element(Msg) {
  html.div([attr.class("controls")], [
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
  ])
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
