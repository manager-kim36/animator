//// Turn a click on the board into drawing source.
////
//// The interpreter only draws lines, so a circle, oval, triangle, or pentagon
//// is a closed chain of Path(Line(...)) segments. The new source is what the
//// editor already evaluates: nothing here draws on the canvas itself.
////
//// A new drawing starts as default_code, a single placeholder line. The first
//// shape replaces that. Any other program keeps its draw function and gains
//// the shape's paths, so placing another shape adds to the picture.

import gleam/float
import gleam/int
import gleam/list
import gleam/string

/// A shape the board can stamp. The outline is line segments, not a new
/// interpreter shape.
pub type Tool {
  Circle
  Square
  Oval
  Triangle
  Pentagon
}

pub fn tools() -> List(Tool) {
  [Circle, Square, Oval, Triangle, Pentagon]
}

pub fn label(tool: Tool) -> String {
  case tool {
    Circle -> "circle"
    Square -> "square"
    Oval -> "oval"
    Triangle -> "triangle"
    Pentagon -> "pentagon"
  }
}

pub fn hint(tool: Tool) -> String {
  "Place a " <> label(tool) <> " on the board"
}

// World coordinates, matching shape.gleam: a 1000-wide box centred on the
// origin. offset_x/offset_y are canvas pixels; width/height are the canvas
// element's CSS size.
pub fn world_point(
  offset_x: Float,
  offset_y: Float,
  width: Float,
  height: Float,
) -> Result(#(Int, Int), Nil) {
  case width >. 0.0 && height >. 0.0 {
    True ->
      Ok(#(
        float.round(offset_x /. width *. 1000.0 -. 500.0),
        float.round(offset_y /. height *. 1000.0 -. 500.0),
      ))
    False -> Error(Nil)
  }
}

/// Source with one shape added at (x, y). `default_source` is the placeholder
/// a new drawing starts from; that text is replaced, and every other program
/// keeps what it already draws.
pub fn insert(
  source: String,
  default_source: String,
  tool: Tool,
  x: Int,
  y: Int,
) -> String {
  let block = shape_block(tool, x, y)
  case same_source(source, default_source) {
    True -> fresh(block)
    False ->
      case splice_shapes(source, block) {
        Ok(next) -> next
        Error(_) -> add_shapes(source, block)
      }
  }
}

// ── Writing source ────────────────────────────────────────────────────────────

// The list of placed shapes is bracketed by these two comments so a later
// placement can append paths without parsing the rest of the program.
const list_header = "  [\n    // shapes placed on the board\n"

const list_footer = "\n    // end shapes\n  ]"

fn same_source(a: String, b: String) -> Bool {
  normalize(a) == normalize(b)
}

fn normalize(source: String) -> String {
  string.trim(string.replace(source, "\r", ""))
}

fn fresh(block: String) -> String {
  "fn draw(shape_slider: Int) -> List(Path) {\n"
  <> list_header
  <> block
  <> list_footer
  <> "\n}\n"
}

// The program already has drawings. Append the shape's paths to the placed
// list when that list is still in the form this module writes; otherwise add
// a draw that keeps the old one and concatenates the new paths.
fn add_shapes(source: String, block: String) -> String {
  case string.contains(source, "fn animator_scene(") {
    True -> append_extra(source, block)
    False ->
      case rename_draw(source) {
        Ok(scene) -> draw_append() <> "\n" <> placed_fn(block) <> "\n" <> scene
        Error(_) -> draw_only() <> "\n" <> placed_fn(block) <> "\n" <> source
      }
  }
}

fn draw_append() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {\n  list.append(animator_scene(shape_slider), animator_placed())\n}\n"
}

fn draw_only() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {\n  animator_placed()\n}\n"
}

fn placed_fn(block: String) -> String {
  "fn animator_placed() -> List(Path) {\n"
  <> list_header
  <> block
  <> list_footer
  <> "\n}\n"
}

fn splice_shapes(source: String, block: String) -> Result(String, Nil) {
  case string.split_once(source, list_header) {
    Error(_) -> Error(Nil)
    Ok(#(before, after)) ->
      case string.split_once(after, list_footer) {
        Error(_) -> Error(Nil)
        Ok(#(existing, rest)) ->
          Ok(
            before
            <> list_header
            <> join_blocks(existing, block)
            <> list_footer
            <> rest,
          )
      }
  }
}

fn join_blocks(existing: String, block: String) -> String {
  case string.trim(existing) == "" {
    True -> block
    False -> string.trim_end(existing) <> "\n" <> block
  }
}

// The placed list was edited out of the shape this module searches for, but
// the old drawing is already behind animator_scene. Add another list and
// append it at the existing animator_placed() call.
fn append_extra(source: String, block: String) -> String {
  let name = extra_name(source, 2)
  let func =
    "\nfn "
    <> name
    <> "() -> List(Path) {\n"
    <> list_header
    <> block
    <> list_footer
    <> "\n}\n"
  case inject_placed_call(source, name) {
    Ok(next) -> next <> func
    Error(_) -> source <> func
  }
}

fn extra_name(source: String, n: Int) -> String {
  let name = "animator_placed_" <> int.to_string(n)
  case string.contains(source, "fn " <> name <> "(") {
    True -> extra_name(source, n + 1)
    False -> name
  }
}

fn inject_placed_call(source: String, name: String) -> Result(String, Nil) {
  let needle = "animator_placed()"
  case string.split_once(source, needle) {
    Error(_) -> Error(Nil)
    Ok(#(before, after)) ->
      case string.ends_with(string.trim_end(before), "fn") {
        True ->
          case inject_placed_call(after, name) {
            Ok(rest) -> Ok(before <> needle <> rest)
            Error(_) -> Error(Nil)
          }
        False ->
          Ok(
            before
            <> "list.append(animator_placed(), "
            <> name
            <> "())"
            <> after,
          )
      }
  }
}

// The original draw keeps its body under a new name, and calls of it (a
// recursive draw(n - 1), for instance) follow. The wrapper added afterwards
// is the draw the app runs.
fn rename_draw(source: String) -> Result(String, Nil) {
  let renamed = replace_draw_calls(string.to_graphemes(source), True, [])
  case renamed == source {
    True -> Error(Nil)
    False -> Ok(renamed)
  }
}

fn replace_draw_calls(
  chars: List(String),
  at_boundary: Bool,
  acc: List(String),
) -> String {
  case chars {
    [] -> string.concat(list.reverse(acc))
    ["d", "r", "a", "w", "(", ..rest] ->
      case at_boundary {
        True -> replace_draw_calls(rest, True, push("animator_scene(", acc))
        False ->
          replace_draw_calls(["r", "a", "w", "(", ..rest], False, ["d", ..acc])
      }
    [c, ..rest] -> replace_draw_calls(rest, !is_ident(c), [c, ..acc])
  }
}

fn push(word: String, acc: List(String)) -> List(String) {
  list.fold(string.to_graphemes(word), acc, fn(acc, c) { [c, ..acc] })
}

fn is_ident(c: String) -> Bool {
  string.contains(
    "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_",
    c,
  )
}

fn shape_block(tool: Tool, x: Int, y: Int) -> String {
  let lines =
    segment_lines(outline(tool, x, y), 0)
    |> string.join("\n")
  "    // "
  <> label(tool)
  <> " at ("
  <> int.to_string(x)
  <> ", "
  <> int.to_string(y)
  <> ")\n"
  <> lines
}

fn segment_lines(points: List(#(Int, Int)), index: Int) -> List(String) {
  case points {
    [first, ..] -> segment_lines_from(list.append(points, [first]), index)
    [] -> []
  }
}

fn segment_lines_from(points: List(#(Int, Int)), index: Int) -> List(String) {
  case points {
    [a, b, ..rest] -> [
      path_line(a, b, index),
      ..segment_lines_from([b, ..rest], index + 1)
    ]
    _ -> []
  }
}

fn path_line(a: #(Int, Int), b: #(Int, Int), index: Int) -> String {
  let #(x0, y0) = a
  let #(x1, y1) = b
  let start = index
  let end = index + 3
  "    Path(Line(Point("
  <> int.to_string(x0)
  <> ", "
  <> int.to_string(y0)
  <> "), Point("
  <> int.to_string(x1)
  <> ", "
  <> int.to_string(y1)
  <> ")), "
  <> int.to_string(start)
  <> ", "
  <> int.to_string(end)
  <> ", 2),"
}

// ── Outlines ──────────────────────────────────────────────────────────────────

// Sides for a circle or oval. Enough that the chord looks curved on the board.
const curve_sides = 24

fn outline(tool: Tool, x: Int, y: Int) -> List(#(Int, Int)) {
  case tool {
    Circle -> ring(x, y, 90.0, 90.0, curve_sides, 0.0)
    // Wider than it is tall, so an oval is distinct from a circle.
    Oval -> ring(x, y, 140.0, 70.0, curve_sides, 0.0)
    Square -> square(x, y, 80)
    // -pi/2 puts a vertex at the top. y grows downward, and sin(-pi/2) is -1.
    Triangle -> ring(x, y, 100.0, 100.0, 3, float.negate(half_pi))
    Pentagon -> ring(x, y, 100.0, 100.0, 5, float.negate(half_pi))
  }
}

fn square(cx: Int, cy: Int, half: Int) -> List(#(Int, Int)) {
  let left = cx - half
  let right = cx + half
  let top = cy - half
  let bottom = cy + half
  [#(left, top), #(right, top), #(right, bottom), #(left, bottom)]
}

fn ring(
  cx: Int,
  cy: Int,
  rx: Float,
  ry: Float,
  sides: Int,
  start: Float,
) -> List(#(Int, Int)) {
  vertices(cx, cy, rx, ry, sides, start, 0)
}

fn vertices(
  cx: Int,
  cy: Int,
  rx: Float,
  ry: Float,
  sides: Int,
  start: Float,
  i: Int,
) -> List(#(Int, Int)) {
  case i == sides {
    True -> []
    False -> {
      let turn = int.to_float(i) /. int.to_float(sides)
      let theta = start +. turn *. tau
      let x = int.to_float(cx) +. rx *. cos(theta)
      let y = int.to_float(cy) +. ry *. sin(theta)
      [
        #(float.round(x), float.round(y)),
        ..vertices(cx, cy, rx, ry, sides, start, i + 1)
      ]
    }
  }
}

// ── Sine and cosine ───────────────────────────────────────────────────────────
//
// The drawing language has no decimals and no trigonometry, so the outline is
// computed here and written out as whole-number points.

const pi = 3.141592653589793

const tau = 6.283185307179586

const half_pi = 1.5707963267948966

fn sin(x: Float) -> Float {
  let x = wrap_pi(x)
  case x >. half_pi {
    True -> sin_series(pi -. x)
    False ->
      case x <. float.negate(half_pi) {
        True -> float.negate(sin_series(pi +. x))
        False -> sin_series(x)
      }
  }
}

fn cos(x: Float) -> Float {
  sin(x +. half_pi)
}

fn wrap_pi(x: Float) -> Float {
  case float.modulo(x, tau) {
    Ok(m) ->
      case m >. pi {
        True -> m -. tau
        False -> m
      }
    Error(_) -> x
  }
}

// Eight terms of the Taylor series. x is in [-pi/2, pi/2].
fn sin_series(x: Float) -> Float {
  sin_terms(7, x, x, x *. x, 1)
}

fn sin_terms(left: Int, sum: Float, term: Float, x2: Float, n: Int) -> Float {
  case left {
    0 -> sum
    _ -> {
      let denom = int.to_float(2 * n * { 2 * n + 1 })
      let next = float.negate(term) *. x2 /. denom
      sin_terms(left - 1, sum +. next, next, x2, n + 1)
    }
  }
}
