import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/order.{type Order}
import gleam/regexp.{Match}
import gleam/result
import gleam/string
import gleam/yielder

pub fn parse1(input: String) {
  input
  |> string.trim
  |> string.replace("[", "")
  |> string.replace("]", "")
  |> string.split(" ")
}

pub type Operation {
  Append(value: String)
  Multiply(value: String)
  Divide(value: String)
  Replace(each: String, with: String)
  Oct
  Bksp
}

pub fn parse_operation(token: String) -> Operation {
  case token {
    "*" <> rest -> Multiply(rest)
    "/" <> rest -> Divide(rest)
    "oct" -> Oct
    "bksp" -> Bksp
    _ ->
      case string.split(token, "->") {
        [each, with] -> Replace(each, with)
        _ -> Append(token)
      }
  }
}

pub fn apply(display: String, op: Operation) -> String {
  case op {
    Append(value) -> append(display, value)
    Multiply(value) -> multiply(display, value)
    Divide(value) -> divide(display, value)
    Replace(each, with) -> replace(display, each, with)
    Oct -> oct(display)
    Bksp -> bksp(display)
  }
}

pub fn append(display: String, value: String) -> String {
  string.append(display, value)
}

pub fn multiply(display: String, value: String) -> String {
  int.to_string(
    { int.parse(display) |> result.unwrap(or: 0) }
    * { int.parse(value) |> result.unwrap(or: 0) },
  )
}

pub fn divide(display: String, value: String) -> String {
  int.to_string(
    { int.parse(display) |> result.unwrap(or: 0) }
    / { int.parse(value) |> result.unwrap(or: 0) },
  )
}

pub fn replace(display: String, each: String, with: String) -> String {
  string.replace(display, each: each, with: with)
}

pub fn oct(display: String) -> String {
  display
  |> int.parse
  |> result.unwrap(or: 0)
  |> int.to_base8
}

pub fn bksp(display: String) -> String {
  case string.drop_start(display, 1) {
    "" -> "0"
    x -> x
  }
}

pub fn pt_1(input: String) {
  todo as "part 1 not implemented"
}

pub fn pt_2(input: String) {
  todo as "part 2 not implemented"
}
