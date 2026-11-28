//# sourceMappingURL=data.mjs.map
import * as $json from "../gleam_json/gleam/json.mjs";
import * as $decode from "../gleam_stdlib/gleam/dynamic/decode.mjs";
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import * as $result from "../gleam_stdlib/gleam/result.mjs";
import {
  storageGet as storage_get,
  storageSet as storage_set,
  promptDrawingName as prompt_drawing_name,
} from "./data_ffi.mjs";
import {
  Ok,
  Error,
  Empty as $Empty,
  List$Empty$const as $List$Empty$const,
  prepend as listPrepend,
} from "./gleam.mjs";

export { prompt_drawing_name, storage_get, storage_set };

const open_key = "open";

const drawings_key = "drawings";

/**
 * Replace the saved library. `open` is the drawing that should be showing
 * the next time the page loads.
 */
export function save_library(drawings, open) {
  let payload = $json.array(
    drawings,
    (drawing) => {
      let name = drawing[0];
      let source = drawing[1];
      return $json.preprocessed_array(
        listPrepend(
          $json.string(name),
          listPrepend($json.string(source), $List$Empty$const),
        ),
      );
    },
  );
  storage_set(drawings_key, $json.to_string(payload));
  return storage_set(open_key, open);
}

function stored_open_name(drawings, fallback) {
  let $ = storage_get(open_key);
  if ($ instanceof Ok) {
    let name = $[0];
    let $1 = $list.key_find(drawings, name);
    if ($1 instanceof Ok) {
      return name;
    } else {
      return fallback;
    }
  } else {
    return fallback;
  }
}

function drawing_decoder() {
  return $decode.then$(
    $decode.list($decode.string),
    (parts) => {
      if (parts instanceof $Empty) {
        return $decode.failure(["", ""], "Drawing");
      } else {
        let $ = parts.tail;
        if ($ instanceof $Empty) {
          return $decode.failure(["", ""], "Drawing");
        } else if ($.tail instanceof $Empty) {
          let name = parts.head;
          let source = $.head;
          return $decode.success([name, source]);
        } else {
          return $decode.failure(["", ""], "Drawing");
        }
      }
    },
  );
}

function decode_drawings(raw) {
  let _pipe = $json.parse(raw, $decode.list(drawing_decoder()));
  return $result.map_error(_pipe, (_) => { return undefined; });
}

/**
 * The saved drawings and which one was open, or an Error when nothing usable
 * is stored. A stored open-name that isn't in the list falls back to the first
 * drawing.
 */
export function load_library() {
  return $result.try$(
    storage_get(drawings_key),
    (raw) => {
      return $result.try$(
        decode_drawings(raw),
        (drawings) => {
          if (drawings instanceof $Empty) {
            return new Error(undefined);
          } else {
            let first = drawings.head[0];
            return new Ok([drawings, stored_open_name(drawings, first)]);
          }
        },
      );
    },
  );
}
