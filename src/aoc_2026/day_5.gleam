import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/order.{type Order}
import gleam/regexp.{Match}
import gleam/result
import gleam/string

pub fn parse1(input: String) {
  input
  |> string.trim
  |> string.replace("[", "")
  |> string.replace("]", "")
  |> string.split(" ")
  |> list.map(parse_operation)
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
  case display {
    "0" -> value
    _ -> string.append(display, value)
  }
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

pub fn permutations_up_to_3(items: List(Operation)) -> List(List(Operation)) {
  [0, 1, 2, 3]
  |> list.flat_map(fn(n) { sequences_of_length(items, n) })
}

pub fn sequences_of_length(items: List(a), length: Int) -> List(List(a)) {
  case length {
    0 -> [[]]
    n -> {
      let subsequences = sequences_of_length(items, n - 1)

      list.flat_map(items, fn(first) {
        list.map(subsequences, fn(rest) { [first, ..rest] })
      })
    }
  }
}

pub fn pt_1(input: String) {
  input
  |> parse1
  |> permutations_up_to_3
  |> list.map(fn(operations) { list.fold(operations, "0", apply) })
  |> list.unique
  |> list.map(fn(ans) { int.parse(ans) |> result.unwrap(0) })
  |> list.sort(int.compare)
  // |> list.fold(0, int.add)
}

pub fn pt_2(input: String) {
  todo as "part 2 not implemented"
}
