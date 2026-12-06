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

pub fn pt_1(input: List(List(String))) {
  hash_coords(input)
}

pub fn pt_2(input: List(List(String))) {
  todo as "part 2 not implemented"
}
