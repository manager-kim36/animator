//# sourceMappingURL=place.mjs.map
import * as $float from "../gleam_stdlib/gleam/float.mjs";
import * as $int from "../gleam_stdlib/gleam/int.mjs";
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import * as $string from "../gleam_stdlib/gleam/string.mjs";
import {
  Ok,
  Error,
  Empty as $Empty,
  List$Empty$const as $List$Empty$const,
  prepend as listPrepend,
  CustomType as $CustomType,
  divideFloat,
} from "./gleam.mjs";

export class Circle extends $CustomType {}
export const Tool$Circle$const = new Circle();
export const Tool$Circle = () => Tool$Circle$const;
export const Tool$isCircle = (value) => value instanceof Circle;

export class Square extends $CustomType {}
export const Tool$Square$const = new Square();
export const Tool$Square = () => Tool$Square$const;
export const Tool$isSquare = (value) => value instanceof Square;

export class Oval extends $CustomType {}
export const Tool$Oval$const = new Oval();
export const Tool$Oval = () => Tool$Oval$const;
export const Tool$isOval = (value) => value instanceof Oval;

export class Triangle extends $CustomType {}
export const Tool$Triangle$const = new Triangle();
export const Tool$Triangle = () => Tool$Triangle$const;
export const Tool$isTriangle = (value) => value instanceof Triangle;

export class Pentagon extends $CustomType {}
export const Tool$Pentagon$const = new Pentagon();
export const Tool$Pentagon = () => Tool$Pentagon$const;
export const Tool$isPentagon = (value) => value instanceof Pentagon;

const list_footer = "\n    // end shapes\n  ]";

const list_header = "  [\n    // shapes placed on the board\n";

const half_pi = 1.5707963267948966;

const pi = 3.141592653589793;

const tau = 6.283185307179586;

const curve_sides = 24;

export function tools() {
  return listPrepend(
    Tool$Circle$const,
    listPrepend(
      Tool$Square$const,
      listPrepend(
        Tool$Oval$const,
        listPrepend(
          Tool$Triangle$const,
          listPrepend(Tool$Pentagon$const, $List$Empty$const),
        ),
      ),
    ),
  );
}

export function label(tool) {
  if (tool instanceof Circle) {
    return "circle";
  } else if (tool instanceof Square) {
    return "square";
  } else if (tool instanceof Oval) {
    return "oval";
  } else if (tool instanceof Triangle) {
    return "triangle";
  } else {
    return "pentagon";
  }
}

export function hint(tool) {
  return ("Place a " + label(tool)) + " on the board";
}

export function world_point(offset_x, offset_y, width, height) {
  let $ = (width > 0.0) && (height > 0.0);
  if ($) {
    return new Ok(
      [
        $float.round(((divideFloat(offset_x, width)) * 1000.0) - 500.0),
        $float.round(((divideFloat(offset_y, height)) * 1000.0) - 500.0),
      ],
    );
  } else {
    return new Error(undefined);
  }
}

function placed_fn(block) {
  return ((("fn animator_placed() -> List(Path) {\n" + list_header) + block) + list_footer) + "\n}\n";
}

function draw_only() {
  return "fn draw(shape_slider: Int) -> List(Path) {\n  animator_placed()\n}\n";
}

function draw_append() {
  return "fn draw(shape_slider: Int) -> List(Path) {\n  list.append(animator_scene(shape_slider), animator_placed())\n}\n";
}

function is_ident(c) {
  return $string.contains(
    "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_",
    c,
  );
}

function push(word, acc) {
  return $list.fold(
    $string.to_graphemes(word),
    acc,
    (acc, c) => { return listPrepend(c, acc); },
  );
}

function replace_draw_calls(loop$chars, loop$at_boundary, loop$acc) {
  while (true) {
    let chars = loop$chars;
    let at_boundary = loop$at_boundary;
    let acc = loop$acc;
    if (chars instanceof $Empty) {
      return $string.concat($list.reverse(acc));
    } else {
      let $ = chars.tail;
      if ($ instanceof $Empty) {
        let c = chars.head;
        let rest = $;
        loop$chars = rest;
        loop$at_boundary = !is_ident(c);
        loop$acc = listPrepend(c, acc);
      } else {
        let $1 = $.tail;
        if ($1 instanceof $Empty) {
          let c = chars.head;
          let rest = $;
          loop$chars = rest;
          loop$at_boundary = !is_ident(c);
          loop$acc = listPrepend(c, acc);
        } else {
          let $2 = $1.tail;
          if ($2 instanceof $Empty) {
            let c = chars.head;
            let rest = $;
            loop$chars = rest;
            loop$at_boundary = !is_ident(c);
            loop$acc = listPrepend(c, acc);
          } else {
            let $3 = $2.tail;
            if ($3 instanceof $Empty) {
              let c = chars.head;
              let rest = $;
              loop$chars = rest;
              loop$at_boundary = !is_ident(c);
              loop$acc = listPrepend(c, acc);
            } else {
              let $4 = chars.head;
              if (
                $4 === "d" &&
                $.head === "r" &&
                $1.head === "a" &&
                $2.head === "w" &&
                $3.head === "("
              ) {
                let rest = $3.tail;
                if (at_boundary) {
                  loop$chars = rest;
                  loop$at_boundary = true;
                  loop$acc = push("animator_scene(", acc);
                } else {
                  loop$chars = listPrepend(
                    "r",
                    listPrepend("a", listPrepend("w", listPrepend("(", rest))),
                  );
                  loop$at_boundary = false;
                  loop$acc = listPrepend("d", acc);
                }
              } else {
                let c = $4;
                let rest = $;
                loop$chars = rest;
                loop$at_boundary = !is_ident(c);
                loop$acc = listPrepend(c, acc);
              }
            }
          }
        }
      }
    }
  }
}

function rename_draw(source) {
  let renamed = replace_draw_calls(
    $string.to_graphemes(source),
    true,
    $List$Empty$const,
  );
  let $ = renamed === source;
  if ($) {
    return new Error(undefined);
  } else {
    return new Ok(renamed);
  }
}

function inject_placed_call(source, name) {
  let needle = "animator_placed()";
  let $ = $string.split_once(source, needle);
  if ($ instanceof Ok) {
    let before = $[0][0];
    let after = $[0][1];
    let $1 = $string.ends_with($string.trim_end(before), "fn");
    if ($1) {
      let $2 = inject_placed_call(after, name);
      if ($2 instanceof Ok) {
        let rest = $2[0];
        return new Ok((before + needle) + rest);
      } else {
        return new Error(undefined);
      }
    } else {
      return new Ok(
        (((before + "list.append(animator_placed(), ") + name) + "())") + after,
      );
    }
  } else {
    return new Error(undefined);
  }
}

function extra_name(loop$source, loop$n) {
  while (true) {
    let source = loop$source;
    let n = loop$n;
    let name = "animator_placed_" + $int.to_string(n);
    let $ = $string.contains(source, ("fn " + name) + "(");
    if ($) {
      loop$source = source;
      loop$n = n + 1;
    } else {
      return name;
    }
  }
}

function append_extra(source, block) {
  let name = extra_name(source, 2);
  let func = ((((("\nfn " + name) + "() -> List(Path) {\n") + list_header) + block) + list_footer) + "\n}\n";
  let $ = inject_placed_call(source, name);
  if ($ instanceof Ok) {
    let next = $[0];
    return next + func;
  } else {
    return source + func;
  }
}

function add_shapes(source, block) {
  let $ = $string.contains(source, "fn animator_scene(");
  if ($) {
    return append_extra(source, block);
  } else {
    let $1 = rename_draw(source);
    if ($1 instanceof Ok) {
      let scene = $1[0];
      return (((draw_append() + "\n") + placed_fn(block)) + "\n") + scene;
    } else {
      return (((draw_only() + "\n") + placed_fn(block)) + "\n") + source;
    }
  }
}

function join_blocks(existing, block) {
  let $ = $string.trim(existing) === "";
  if ($) {
    return block;
  } else {
    return ($string.trim_end(existing) + "\n") + block;
  }
}

function splice_shapes(source, block) {
  let $ = $string.split_once(source, list_header);
  if ($ instanceof Ok) {
    let before = $[0][0];
    let after = $[0][1];
    let $1 = $string.split_once(after, list_footer);
    if ($1 instanceof Ok) {
      let existing = $1[0][0];
      let rest = $1[0][1];
      return new Ok(
        (((before + list_header) + join_blocks(existing, block)) + list_footer) + rest,
      );
    } else {
      return new Error(undefined);
    }
  } else {
    return new Error(undefined);
  }
}

function fresh(block) {
  return ((("fn draw(shape_slider: Int) -> List(Path) {\n" + list_header) + block) + list_footer) + "\n}\n";
}

function normalize(source) {
  return $string.trim($string.replace(source, "\r", ""));
}

function same_source(a, b) {
  return normalize(a) === normalize(b);
}

function sin_terms(loop$left, loop$sum, loop$term, loop$x2, loop$n) {
  while (true) {
    let left = loop$left;
    let sum = loop$sum;
    let term = loop$term;
    let x2 = loop$x2;
    let n = loop$n;
    if (left === 0) {
      return sum;
    } else {
      let denom = $int.to_float(2 * n * (2 * n + 1));
      let next = divideFloat(($float.negate(term) * x2), denom);
      loop$left = left - 1;
      loop$sum = sum + next;
      loop$term = next;
      loop$x2 = x2;
      loop$n = n + 1;
    }
  }
}

function sin_series(x) {
  return sin_terms(7, x, x, x * x, 1);
}

function wrap_pi(x) {
  let $ = $float.modulo(x, tau);
  if ($ instanceof Ok) {
    let m = $[0];
    let $1 = m > pi;
    if ($1) {
      return m - tau;
    } else {
      return m;
    }
  } else {
    return x;
  }
}

function sin(x) {
  let x$1 = wrap_pi(x);
  let $ = x$1 > half_pi;
  if ($) {
    return sin_series(pi - x$1);
  } else {
    let $1 = x$1 < $float.negate(half_pi);
    if ($1) {
      return $float.negate(sin_series(pi + x$1));
    } else {
      return sin_series(x$1);
    }
  }
}

function cos(x) {
  return sin(x + half_pi);
}

function vertices(cx, cy, rx, ry, sides, start, i) {
  let $ = i === sides;
  if ($) {
    return $List$Empty$const;
  } else {
    let turn = divideFloat($int.to_float(i), $int.to_float(sides));
    let theta = start + (turn * tau);
    let x = $int.to_float(cx) + (rx * cos(theta));
    let y = $int.to_float(cy) + (ry * sin(theta));
    return listPrepend(
      [$float.round(x), $float.round(y)],
      vertices(cx, cy, rx, ry, sides, start, i + 1),
    );
  }
}

function ring(cx, cy, rx, ry, sides, start) {
  return vertices(cx, cy, rx, ry, sides, start, 0);
}

function square(cx, cy, half) {
  let left = cx - half;
  let right = cx + half;
  let top = cy - half;
  let bottom = cy + half;
  return listPrepend(
    [left, top],
    listPrepend(
      [right, top],
      listPrepend(
        [right, bottom],
        listPrepend([left, bottom], $List$Empty$const),
      ),
    ),
  );
}

function outline(tool, x, y) {
  if (tool instanceof Circle) {
    return ring(x, y, 90.0, 90.0, curve_sides, 0.0);
  } else if (tool instanceof Square) {
    return square(x, y, 80);
  } else if (tool instanceof Oval) {
    return ring(x, y, 140.0, 70.0, curve_sides, 0.0);
  } else if (tool instanceof Triangle) {
    return ring(x, y, 100.0, 100.0, 3, $float.negate(half_pi));
  } else {
    return ring(x, y, 100.0, 100.0, 5, $float.negate(half_pi));
  }
}

function path_line(a, b, index) {
  let x0 = a[0];
  let y0 = a[1];
  let x1 = b[0];
  let y1 = b[1];
  let start = index;
  let end = index + 3;
  return ((((((((((("    Path(Line(Point(" + $int.to_string(x0)) + ", ") + $int.to_string(
    y0,
  )) + "), Point(") + $int.to_string(x1)) + ", ") + $int.to_string(y1)) + ")), ") + $int.to_string(
    start,
  )) + ", ") + $int.to_string(end)) + ", 2),";
}

function segment_lines_from(points, index) {
  if (points instanceof $Empty) {
    return $List$Empty$const;
  } else {
    let $ = points.tail;
    if ($ instanceof $Empty) {
      return $List$Empty$const;
    } else {
      let a = points.head;
      let b = $.head;
      let rest = $.tail;
      return listPrepend(
        path_line(a, b, index),
        segment_lines_from(listPrepend(b, rest), index + 1),
      );
    }
  }
}

function segment_lines(points, index) {
  if (points instanceof $Empty) {
    return points;
  } else {
    let first = points.head;
    return segment_lines_from(
      $list.append(points, listPrepend(first, $List$Empty$const)),
      index,
    );
  }
}

function shape_block(tool, x, y) {
  let _block;
  let _pipe = segment_lines(outline(tool, x, y), 0);
  _block = $string.join(_pipe, "\n");
  let lines = _block;
  return (((((("    // " + label(tool)) + " at (") + $int.to_string(x)) + ", ") + $int.to_string(
    y,
  )) + ")\n") + lines;
}

/**
 * Source with one shape added at (x, y). `default_source` is the placeholder
 * a new drawing starts from; that text is replaced, and every other program
 * keeps what it already draws.
 */
export function insert(source, default_source, tool, x, y) {
  let block = shape_block(tool, x, y);
  let $ = same_source(source, default_source);
  if ($) {
    return fresh(block);
  } else {
    let $1 = splice_shapes(source, block);
    if ($1 instanceof Ok) {
      let next = $1[0];
      return next;
    } else {
      return add_shapes(source, block);
    }
  }
}
