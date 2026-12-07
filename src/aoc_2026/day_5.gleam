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

pub fn replace(display: String, value: String) -> String {
  let values = string.split(value, "->")
  string.replace(
    display,
    each: list.first(values) |> result.unwrap(""),
    with: list.last(values) |> result.unwrap(""),
  )
}

pub fn pt_1(input: String) {
  todo as "part 1 not implemented"
}

pub fn pt_2(input: String) {
  todo as "part 2 not implemented"
}
