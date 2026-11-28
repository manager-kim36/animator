//// The library of saved drawings. A drawing is a name and the source of its draw
//// function.
////
//// The browser keeps that library in localStorage, which only stores strings.
//// `drawings` is a JSON list of `[name, source]` pairs, in menu order, and
//// `open` is the name of the drawing to show again after a reload.

import gleam/dynamic/decode
import gleam/json
import gleam/list
import gleam/result

// ── localStorage (data_ffi.mjs) ───────────────────────────────────────────────

/// The string stored in localStorage under key, or an Error if there isn't one.
@external(javascript, "./data_ffi.mjs", "storageGet")
pub fn storage_get(key: String) -> Result(String, Nil)

/// Store value in localStorage under key, replacing anything already there. If that
/// isn't possible, this logs the reason to the browser console.
@external(javascript, "./data_ffi.mjs", "storageSet")
pub fn storage_set(key: String, value: String) -> Nil

// ── The new-drawing prompt (data_ffi.mjs) ─────────────────────────────────────

/// Prompt the user to name a new drawing; "" (empty string) means they
/// cancelled or left it blank.
@external(javascript, "./data_ffi.mjs", "promptDrawingName")
pub fn prompt_drawing_name() -> String

// ── The saved library ─────────────────────────────────────────────────────────

const drawings_key = "drawings"

const open_key = "open"

/// Replace the saved library. `open` is the drawing that should be showing
/// the next time the page loads.
pub fn save_library(drawings: List(#(String, String)), open: String) -> Nil {
  let payload =
    json.array(drawings, fn(drawing) {
      let #(name, source) = drawing
      json.preprocessed_array([json.string(name), json.string(source)])
    })
  storage_set(drawings_key, json.to_string(payload))
  storage_set(open_key, open)
}

/// The saved drawings and which one was open, or an Error when nothing usable
/// is stored. A stored open-name that isn't in the list falls back to the first
/// drawing.
pub fn load_library() -> Result(#(List(#(String, String)), String), Nil) {
  use raw <- result.try(storage_get(drawings_key))
  use drawings <- result.try(decode_drawings(raw))
  case drawings {
    [] -> Error(Nil)
    [#(first, _), ..] -> Ok(#(drawings, stored_open_name(drawings, first)))
  }
}

fn stored_open_name(
  drawings: List(#(String, String)),
  fallback: String,
) -> String {
  case storage_get(open_key) {
    Ok(name) ->
      case list.key_find(drawings, name) {
        Ok(_) -> name
        Error(_) -> fallback
      }
    Error(_) -> fallback
  }
}

fn decode_drawings(raw: String) -> Result(List(#(String, String)), Nil) {
  json.parse(raw, decode.list(drawing_decoder()))
  |> result.map_error(fn(_) { Nil })
}

fn drawing_decoder() -> decode.Decoder(#(String, String)) {
  use parts <- decode.then(decode.list(decode.string))
  case parts {
    [name, source] -> decode.success(#(name, source))
    _ -> decode.failure(#("", ""), "Drawing")
  }
}
