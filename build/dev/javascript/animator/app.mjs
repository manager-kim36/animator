//# sourceMappingURL=app.mjs.map
import * as $decode from "../gleam_stdlib/gleam/dynamic/decode.mjs";
import * as $float from "../gleam_stdlib/gleam/float.mjs";
import * as $int from "../gleam_stdlib/gleam/int.mjs";
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import * as $option from "../gleam_stdlib/gleam/option.mjs";
import { Some, Option$None$const } from "../gleam_stdlib/gleam/option.mjs";
import * as $result from "../gleam_stdlib/gleam/result.mjs";
import * as $string from "../gleam_stdlib/gleam/string.mjs";
import * as $lustre from "../lustre/lustre.mjs";
import * as $attr from "../lustre/lustre/attribute.mjs";
import * as $effect from "../lustre/lustre/effect.mjs";
import * as $element from "../lustre/lustre/element.mjs";
import * as $html from "../lustre/lustre/element/html.mjs";
import * as $event from "../lustre/lustre/event.mjs";
import * as $builtins from "./builtins.mjs";
import * as $data from "./data.mjs";
import * as $drawing from "./drawing.mjs";
import * as $editor from "./editor.mjs";
import * as $errors from "./errors.mjs";
import * as $examples from "./examples.mjs";
import {
  Ok,
  Error,
  Empty as $Empty,
  List$Empty$const as $List$Empty$const,
  prepend as listPrepend,
  CustomType as $CustomType,
  makeError,
  isEqual,
} from "./gleam.mjs";
import * as $parser from "./parser.mjs";
import * as $place from "./place.mjs";
import * as $render from "./render.mjs";
import * as $shape from "./shape.mjs";

const FILEPATH = "src/app.gleam";

export class Model extends $CustomType {
  constructor(source, code_open, output, shape_slider, speed, drawings, drawing_name, tool) {
    super();
    this.source = source;
    this.code_open = code_open;
    this.output = output;
    this.shape_slider = shape_slider;
    this.speed = speed;
    this.drawings = drawings;
    this.drawing_name = drawing_name;
    this.tool = tool;
  }
}
export const Model$Model = (source, code_open, output, shape_slider, speed, drawings, drawing_name, tool) =>
  new Model(source,
  code_open,
  output,
  shape_slider,
  speed,
  drawings,
  drawing_name,
  tool);
export const Model$isModel = (value) => value instanceof Model;
export const Model$Model$source = (value) => value.source;
export const Model$Model$0 = (value) => value.source;
export const Model$Model$code_open = (value) => value.code_open;
export const Model$Model$1 = (value) => value.code_open;
export const Model$Model$output = (value) => value.output;
export const Model$Model$2 = (value) => value.output;
export const Model$Model$shape_slider = (value) => value.shape_slider;
export const Model$Model$3 = (value) => value.shape_slider;
export const Model$Model$speed = (value) => value.speed;
export const Model$Model$4 = (value) => value.speed;
export const Model$Model$drawings = (value) => value.drawings;
export const Model$Model$5 = (value) => value.drawings;
export const Model$Model$drawing_name = (value) => value.drawing_name;
export const Model$Model$6 = (value) => value.drawing_name;
export const Model$Model$tool = (value) => value.tool;
export const Model$Model$7 = (value) => value.tool;

export class SetCode extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SetCode = ($0) => new SetCode($0);
export const Msg$isSetCode = (value) => value instanceof SetCode;
export const Msg$SetCode$0 = (value) => value[0];

export class SetShape extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SetShape = ($0) => new SetShape($0);
export const Msg$isSetShape = (value) => value instanceof SetShape;
export const Msg$SetShape$0 = (value) => value[0];

export class SetSpeed extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SetSpeed = ($0) => new SetSpeed($0);
export const Msg$isSetSpeed = (value) => value instanceof SetSpeed;
export const Msg$SetSpeed$0 = (value) => value[0];

export class ToggleCode extends $CustomType {}
export const Msg$ToggleCode$const = new ToggleCode();
export const Msg$ToggleCode = () => Msg$ToggleCode$const;
export const Msg$isToggleCode = (value) => value instanceof ToggleCode;

export class Restore extends $CustomType {
  constructor($0, $1) {
    super();
    this[0] = $0;
    this[1] = $1;
  }
}
export const Msg$Restore = ($0, $1) => new Restore($0, $1);
export const Msg$isRestore = (value) => value instanceof Restore;
export const Msg$Restore$0 = (value) => value[0];
export const Msg$Restore$1 = (value) => value[1];

export class SelectDrawing extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SelectDrawing = ($0) => new SelectDrawing($0);
export const Msg$isSelectDrawing = (value) => value instanceof SelectDrawing;
export const Msg$SelectDrawing$0 = (value) => value[0];

export class AddDrawing extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$AddDrawing = ($0) => new AddDrawing($0);
export const Msg$isAddDrawing = (value) => value instanceof AddDrawing;
export const Msg$AddDrawing$0 = (value) => value[0];

export class SelectTool extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SelectTool = ($0) => new SelectTool($0);
export const Msg$isSelectTool = (value) => value instanceof SelectTool;
export const Msg$SelectTool$0 = (value) => value[0];

export class PlaceShape extends $CustomType {
  constructor($0, $1, $2, $3) {
    super();
    this[0] = $0;
    this[1] = $1;
    this[2] = $2;
    this[3] = $3;
  }
}
export const Msg$PlaceShape = ($0, $1, $2, $3) =>
  new PlaceShape($0, $1, $2, $3);
export const Msg$isPlaceShape = (value) => value instanceof PlaceShape;
export const Msg$PlaceShape$0 = (value) => value[0];
export const Msg$PlaceShape$1 = (value) => value[1];
export const Msg$PlaceShape$2 = (value) => value[2];
export const Msg$PlaceShape$3 = (value) => value[3];

const path_colors = /* @__PURE__ */ listPrepend(
  "#e8d8b0",
  listPrepend(
    "#89ddff",
    listPrepend(
      "#c792ea",
      listPrepend(
        "#c3e88d",
        listPrepend(
          "#f78c6c",
          listPrepend("#82aaff", listPrepend("#ffcb6b", $List$Empty$const)),
        ),
      ),
    ),
  ),
);

const default_code = "fn draw(shape_slider: Int) -> List(Path) {\n  [Path(Line(Point(0, 0), Point(100, 100)), 0, 10, 2)]\n}\n";

const speed_start = 1.0;

const new_drawing = "__new_drawing__";

const speed_max = "3";

const speed_min = "-2";

const shape_max = "100";

const shape_min = "0";

/**
 * Your app's public address, once you've deployed it in Problem 13, such as
 * "https://your-username.github.io/animator/".
 */
export const public_url = "";

/**
 * Set to True if you would like your app's URL included in the course gallery.
 */
export const include_app_in_gallery = false;

/**
 * A link to your video from Problem 14, which anyone with the link can watch.
 */
export const video_url = "";

/**
 * Set to True if you would like your video included in the course gallery.
 */
export const include_video_in_gallery = false;

function path_color(index) {
  let count = $list.length(path_colors);
  let _block;
  let $ = $int.modulo(index, count);
  if ($ instanceof Ok) {
    let n = $[0];
    _block = n;
  } else {
    _block = 0;
  }
  let at = _block;
  let $1 = $list.drop(path_colors, at);
  if ($1 instanceof $Empty) {
    return "#e8d8b0";
  } else {
    let color = $1.head;
    return color;
  }
}

function show_drawing(paths) {
  return $render.set_drawing(
    $list.index_map(
      paths,
      (path, index) => { return $render.render_path(path, path_color(index)); },
    ),
  );
}

function starter_library() {
  let $ = $examples.all;
  if ($ instanceof $Empty) {
    return [
      listPrepend(["draw", default_code], $List$Empty$const),
      "draw",
      default_code,
    ];
  } else {
    let drawings = $;
    let name = $.head[0];
    let source = $.head[1];
    return [drawings, name, source];
  }
}

export function init(_) {
  let $ = starter_library();
  let drawings = $[0];
  let drawing_name = $[1];
  let source = $[2];
  return [
    new Model(
      source,
      true,
      "",
      0,
      speed_start,
      drawings,
      drawing_name,
      Option$None$const,
    ),
    $effect.from(
      (dispatch) => {
        let _block;
        let $2 = $data.load_library();
        if ($2 instanceof Ok) {
          let library = $2[0];
          _block = library;
        } else {
          _block = [drawings, drawing_name];
        }
        let $1 = _block;
        let drawings$1 = $1[0];
        let drawing_name$1 = $1[1];
        return dispatch(new Restore(drawings$1, drawing_name$1));
      },
    ),
  ];
}

function run_source(shape_slider, source) {
  let $ = $parser.parse_program(source, $builtins.global_frame());
  if ($ instanceof Ok) {
    let program = $[0];
    let _pipe = $drawing.try_draw(shape_slider, program);
    return $result.map_error(_pipe, $errors.error_message);
  } else {
    return $;
  }
}

function place_shape(model, tool, x, y) {
  let source = $place.insert(model.source, default_code, tool, x, y);
  return [
    model,
    $effect.batch(
      listPrepend(
        $editor.mount(source, (var0) => { return new SetCode(var0); }),
        listPrepend(
          $effect.from((dispatch) => { return dispatch(new SetCode(source)); }),
          listPrepend(
            $effect.from((_) => { return $render.reset_clock(); }),
            $List$Empty$const,
          ),
        ),
      ),
    ),
  ];
}

function parse_rate(text) {
  let $ = $float.parse(text);
  if ($ instanceof Ok) {
    return $;
  } else {
    let $1 = $int.parse(text);
    if ($1 instanceof Ok) {
      let n = $1[0];
      return new Ok($int.to_float(n));
    } else {
      return new Error(undefined);
    }
  }
}

function draw_edited(model, shape_slider, source) {
  let $ = run_source(shape_slider, source);
  if ($ instanceof Ok) {
    let paths = $[0];
    return [
      new Model(
        source,
        model.code_open,
        "",
        shape_slider,
        model.speed,
        model.drawings,
        model.drawing_name,
        model.tool,
      ),
      $effect.from((_) => { return show_drawing(paths); }),
    ];
  } else {
    let message = $[0];
    return [
      new Model(
        source,
        model.code_open,
        message,
        shape_slider,
        model.speed,
        model.drawings,
        model.drawing_name,
        model.tool,
      ),
      $effect.from((_) => { return $render.set_drawing($List$Empty$const); }),
    ];
  }
}

function starter_name() {
  let $ = starter_library();
  let name = $[1];
  return name;
}

function open_known(loop$model, loop$drawings, loop$name) {
  while (true) {
    let model = loop$model;
    let drawings = loop$drawings;
    let name = loop$name;
    let _block;
    let $ = $list.key_find(drawings, name);
    if ($ instanceof Ok) {
      _block = name;
    } else {
      if (drawings instanceof $Empty) {
        _block = name;
      } else {
        let first = drawings.head[0];
        _block = first;
      }
    }
    let name$1 = _block;
    let $1 = $list.key_find(drawings, name$1);
    if ($1 instanceof Ok) {
      let source = $1[0];
      return [
        new Model(
          source,
          model.code_open,
          model.output,
          model.shape_slider,
          model.speed,
          drawings,
          name$1,
          model.tool,
        ),
        $effect.batch(
          listPrepend(
            $editor.mount(source, (var0) => { return new SetCode(var0); }),
            listPrepend(
              $effect.from(
                (dispatch) => { return dispatch(new SetCode(source)); },
              ),
              listPrepend(
                $effect.from((_) => { return $render.reset_clock(); }),
                listPrepend(
                  $effect.from(
                    (_) => { return $data.save_library(drawings, name$1); },
                  ),
                  $List$Empty$const,
                ),
              ),
            ),
          ),
        ),
      ];
    } else {
      loop$model = model;
      loop$drawings = $examples.all;
      loop$name = starter_name();
    }
  }
}

export function update(model, msg) {
  if (msg instanceof SetCode) {
    let text = msg[0];
    let drawings = $list.key_set(model.drawings, model.drawing_name, text);
    let $ = draw_edited(
      new Model(
        model.source,
        model.code_open,
        model.output,
        model.shape_slider,
        model.speed,
        drawings,
        model.drawing_name,
        model.tool,
      ),
      model.shape_slider,
      text,
    );
    let updated = $[0];
    let draw_effect = $[1];
    return [
      updated,
      $effect.batch(
        listPrepend(
          draw_effect,
          listPrepend(
            $effect.from(
              (_) => {
                return $data.save_library(drawings, updated.drawing_name);
              },
            ),
            $List$Empty$const,
          ),
        ),
      ),
    ];
  } else if (msg instanceof SetShape) {
    let text = msg[0];
    let $ = $int.parse(text);
    if ($ instanceof Ok) {
      let shape_slider = $[0];
      return draw_edited(model, shape_slider, model.source);
    } else {
      return [model, $effect.none()];
    }
  } else if (msg instanceof SetSpeed) {
    let text = msg[0];
    let $ = parse_rate(text);
    if ($ instanceof Ok) {
      let rate = $[0];
      return [
        new Model(
          model.source,
          model.code_open,
          model.output,
          model.shape_slider,
          rate,
          model.drawings,
          model.drawing_name,
          model.tool,
        ),
        $effect.from((_) => { return $render.set_speed(rate); }),
      ];
    } else {
      return [model, $effect.none()];
    }
  } else if (msg instanceof ToggleCode) {
    return [
      new Model(
        model.source,
        !model.code_open,
        model.output,
        model.shape_slider,
        model.speed,
        model.drawings,
        model.drawing_name,
        model.tool,
      ),
      $effect.none(),
    ];
  } else if (msg instanceof Restore) {
    let drawings = msg[0];
    let name = msg[1];
    return open_known(model, drawings, name);
  } else if (msg instanceof SelectDrawing) {
    let name = msg[0];
    let $ = name === new_drawing;
    if ($) {
      return [
        model,
        $effect.from(
          (dispatch) => {
            let $1 = $string.trim($data.prompt_drawing_name());
            if ($1 === "") {
              return undefined;
            } else {
              let name$1 = $1;
              return dispatch(new AddDrawing(name$1));
            }
          },
        ),
      ];
    } else {
      let $1 = name === model.drawing_name;
      if ($1) {
        return [model, $effect.none()];
      } else {
        return open_known(model, model.drawings, name);
      }
    }
  } else if (msg instanceof AddDrawing) {
    let name = msg[0];
    let $ = (name === "") || (name === new_drawing);
    if ($) {
      return [model, $effect.none()];
    } else {
      let $1 = $list.key_find(model.drawings, name);
      if ($1 instanceof Ok) {
        let $2 = name === model.drawing_name;
        if ($2) {
          return [model, $effect.none()];
        } else {
          return open_known(model, model.drawings, name);
        }
      } else {
        return open_known(
          model,
          $list.append(
            model.drawings,
            listPrepend([name, default_code], $List$Empty$const),
          ),
          name,
        );
      }
    }
  } else if (msg instanceof SelectTool) {
    let tool = msg[0];
    return [
      new Model(
        model.source,
        model.code_open,
        model.output,
        model.shape_slider,
        model.speed,
        model.drawings,
        model.drawing_name,
        (() => {
          let $ = model.tool;
          if ($ instanceof Some) {
            let current = $[0];
            let $1 = isEqual(current, tool);
            if ($1) {
              return Option$None$const;
            } else {
              return new Some(tool);
            }
          } else {
            return new Some(tool);
          }
        })(),
      ),
      $effect.none(),
    ];
  } else {
    let px = msg[0];
    let py = msg[1];
    let width = msg[2];
    let height = msg[3];
    let $ = model.tool;
    let $1 = $place.world_point(px, py, width, height);
    if ($ instanceof Some && $1 instanceof Ok) {
      let tool = $[0];
      let x = $1[0][0];
      let y = $1[0][1];
      return place_shape(model, tool, x, y);
    } else {
      return [model, $effect.none()];
    }
  }
}

function range_slider(label, test_id, min, max, step, value, on_input) {
  return $html.label(
    listPrepend($attr.class$("control"), $List$Empty$const),
    listPrepend(
      $html.span(
        listPrepend($attr.class$("control-label"), $List$Empty$const),
        listPrepend($html.text(label), $List$Empty$const),
      ),
      listPrepend(
        $html.input(
          listPrepend(
            $attr.type_("range"),
            listPrepend(
              $attr.min(min),
              listPrepend(
                $attr.max(max),
                listPrepend(
                  $attr.step(step),
                  listPrepend(
                    $attr.value(value),
                    listPrepend(
                      $attr.attribute("data-test-id", test_id),
                      listPrepend(
                        $event.on_input(on_input),
                        listPrepend(
                          $event.on_change(on_input),
                          $List$Empty$const,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        listPrepend(
          $html.span(
            listPrepend($attr.class$("control-value"), $List$Empty$const),
            listPrepend($html.text(value), $List$Empty$const),
          ),
          $List$Empty$const,
        ),
      ),
    ),
  );
}

function view_shape_tool(model, tool) {
  let _block;
  let $ = model.tool;
  if ($ instanceof Some) {
    let current = $[0];
    _block = isEqual(current, tool);
  } else {
    _block = false;
  }
  let selected = _block;
  let _block$1;
  if (selected) {
    _block$1 = "true";
  } else {
    _block$1 = "false";
  }
  let pressed = _block$1;
  return $html.button(
    listPrepend(
      $attr.type_("button"),
      listPrepend(
        $attr.classes(
          listPrepend(
            ["shape-tool", true],
            listPrepend(["selected", selected], $List$Empty$const),
          ),
        ),
        listPrepend(
          $attr.attribute("data-test-id", "shape-tool-" + $place.label(tool)),
          listPrepend(
            $attr.attribute("title", $place.hint(tool)),
            listPrepend(
              $attr.attribute("aria-pressed", pressed),
              listPrepend(
                $event.on_click(new SelectTool(tool)),
                $List$Empty$const,
              ),
            ),
          ),
        ),
      ),
    ),
    listPrepend($html.text($place.label(tool)), $List$Empty$const),
  );
}

function view_shape_tools(model) {
  return $html.div(
    listPrepend(
      $attr.class$("shape-tools"),
      listPrepend(
        $attr.attribute("role", "toolbar"),
        listPrepend(
          $attr.attribute("aria-label", "Shapes"),
          listPrepend(
            $attr.attribute("data-test-id", "shape-tools"),
            $List$Empty$const,
          ),
        ),
      ),
    ),
    $list.append(
      listPrepend(
        $html.span(
          listPrepend($attr.class$("shape-tools-label"), $List$Empty$const),
          listPrepend($html.text("place"), $List$Empty$const),
        ),
        $List$Empty$const,
      ),
      $list.map(
        $place.tools(),
        (tool) => { return view_shape_tool(model, tool); },
      ),
    ),
  );
}

function view_controls(model) {
  return $html.div(
    listPrepend($attr.class$("controls"), $List$Empty$const),
    listPrepend(
      view_shape_tools(model),
      listPrepend(
        $html.div(
          listPrepend($attr.class$("sliders"), $List$Empty$const),
          listPrepend(
            range_slider(
              "shape",
              "shape-slider",
              shape_min,
              shape_max,
              "1",
              $int.to_string(model.shape_slider),
              (var0) => { return new SetShape(var0); },
            ),
            listPrepend(
              range_slider(
                "speed",
                "speed-slider",
                speed_min,
                speed_max,
                "0.1",
                $float.to_string(model.speed),
                (var0) => { return new SetSpeed(var0); },
              ),
              $List$Empty$const,
            ),
          ),
        ),
        $List$Empty$const,
      ),
    ),
  );
}

function view_error(model) {
  let $ = model.output;
  if ($ === "") {
    return $element.none();
  } else {
    let message = $;
    return $html.pre(
      listPrepend($attr.class$("canvas-error"), $List$Empty$const),
      listPrepend($html.text(message), $List$Empty$const),
    );
  }
}

function on_board_click() {
  return $event.on(
    "click",
    $decode.field(
      "offsetX",
      $decode.float,
      (x) => {
        return $decode.field(
          "offsetY",
          $decode.float,
          (y) => {
            return $decode.subfield(
              listPrepend(
                "target",
                listPrepend("clientWidth", $List$Empty$const),
              ),
              $decode.float,
              (width) => {
                return $decode.subfield(
                  listPrepend(
                    "target",
                    listPrepend("clientHeight", $List$Empty$const),
                  ),
                  $decode.float,
                  (height) => {
                    return $decode.success(new PlaceShape(x, y, width, height));
                  },
                );
              },
            );
          },
        );
      },
    ),
  );
}

function view_canvas(model) {
  let _block;
  let $ = model.tool;
  if ($ instanceof Some) {
    _block = "canvas placing";
  } else {
    _block = "canvas";
  }
  let class$ = _block;
  let _block$1;
  let $1 = model.tool;
  if ($1 instanceof Some) {
    let tool = $1[0];
    _block$1 = "Click to place a " + $place.label(tool);
  } else {
    _block$1 = "Choose a shape, then click the board";
  }
  let title = _block$1;
  return $html.canvas(
    listPrepend(
      $attr.id("animation-canvas"),
      listPrepend(
        $attr.class$(class$),
        listPrepend(
          $attr.attribute("title", title),
          listPrepend(on_board_click(), $List$Empty$const),
        ),
      ),
    ),
  );
}

function view_reveal_code(model) {
  let $ = model.code_open;
  if ($) {
    return $element.none();
  } else {
    return $html.button(
      listPrepend(
        $attr.class$("icon-btn reveal-code"),
        listPrepend(
          $attr.attribute("title", "Show code"),
          listPrepend($event.on_click(Msg$ToggleCode$const), $List$Empty$const),
        ),
      ),
      listPrepend($html.text("⟩"), $List$Empty$const),
    );
  }
}

function view_anim(model) {
  return $html.div(
    listPrepend($attr.class$("canvas-area"), $List$Empty$const),
    listPrepend(
      view_reveal_code(model),
      listPrepend(
        view_canvas(model),
        listPrepend(
          view_error(model),
          listPrepend(view_controls(model), $List$Empty$const),
        ),
      ),
    ),
  );
}

function view_drawing_menu(model) {
  return $html.select(
    listPrepend(
      $attr.class$("drawing-select"),
      listPrepend(
        $attr.attribute("data-test-id", "drawing-select"),
        listPrepend(
          $attr.value(model.drawing_name),
          listPrepend(
            $event.on_change((var0) => { return new SelectDrawing(var0); }),
            $List$Empty$const,
          ),
        ),
      ),
    ),
    $list.append(
      $list.map(
        model.drawings,
        (drawing) => {
          let name = drawing[0];
          return $html.option(
            listPrepend(
              $attr.value(name),
              listPrepend(
                $attr.selected(name === model.drawing_name),
                $List$Empty$const,
              ),
            ),
            name,
          );
        },
      ),
      listPrepend(
        $html.option(
          listPrepend($attr.value(new_drawing), $List$Empty$const),
          "new drawing",
        ),
        $List$Empty$const,
      ),
    ),
  );
}

export function view(model) {
  let _block;
  let $ = model.code_open;
  if ($) {
    _block = "app";
  } else {
    _block = "app code-hidden";
  }
  let app_class = _block;
  return $html.div(
    listPrepend($attr.class$(app_class), $List$Empty$const),
    listPrepend(
      $html.div(
        listPrepend($attr.class$("code-col"), $List$Empty$const),
        listPrepend(
          $editor.view_panel(view_drawing_menu(model), Msg$ToggleCode$const),
          $List$Empty$const,
        ),
      ),
      listPrepend(view_anim(model), $List$Empty$const),
    ),
  );
}

export function main() {
  let app = $lustre.application(init, update, view);
  let $ = $lustre.start(app, "#app", undefined);
  if (!($ instanceof Ok)) {
    throw makeError(
      "let_assert",
      FILEPATH,
      "app",
      584,
      "main",
      "Pattern match failed, no pattern matched the value.",
      {
        value: $,
        start: 18464,
        end: 18513,
        pattern_start: 18475,
        pattern_end: 18480
      }
    )
  }
  return undefined;
}
