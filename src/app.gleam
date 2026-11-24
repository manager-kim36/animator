//// Animator -- an application for program-generated drawings.

import builtins
import drawing
import editor
import errors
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
  )
}

pub type Msg {
  SetCode(String)

  // Layout controls
  ToggleCode
}

// ── Init ───────────────────────────────────────────────────────────────────────

pub fn init(_flags: Nil) -> #(Model, Effect(Msg)) {
  #(
    Model(source: "", code_open: True, output: ""),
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
    SetCode(text) ->
      case run_source(10, text) {
        // Parsed and evaluated: animate these paths. Speed stays at the canvas
        // default (normal) and the clock stops when the last path finishes.
        Ok(paths) -> #(
          Model(..model, output: "", source: text),
          effect.from(fn(_) { show_drawing(paths) }),
        )
        // Broken (parse or evaluation): tell the user and draw nothing.
        Error(message) -> #(
          Model(..model, output: message, source: text),
          effect.from(fn(_) { render.set_drawing([]) }),
        )
      }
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
