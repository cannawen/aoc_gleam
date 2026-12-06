import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/string

pub fn parse(input: String) -> List(List(String)) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.map(string.to_graphemes)
}

pub fn hash_coords(grid: List(List(String))) -> List(#(Int, Int)) {
  list.index_fold(grid, [], fn(acc, row, r) {
    list.index_fold(row, acc, fn(acc, cell, c) {
      case cell {
        "#" -> [#(r, c), ..acc]
        _ -> acc
      }
    })
  })
}

pub fn is_square(corners: List(#(Int, Int))) -> Bool {
  let xs = list.map(corners, fn(coord) { coord.0 }) |> list.unique
  let ys = list.map(corners, fn(coord) { coord.1 }) |> list.unique
  case xs, ys {
    [x1, x2], [y1, y2] -> {
      int.absolute_value(x2 - x1) == int.absolute_value(y2 - y1)
    }
    _, _ -> False
  }
}

pub fn pt_1(input: List(List(String))) {
  hash_coords(input)
  |> list.combinations(4)
  // |> list.filter(is_square)
  |> list.count(is_square)
}

pub fn pt_2(input: List(List(String))) {
  todo as "part 2 not implemented"
}
