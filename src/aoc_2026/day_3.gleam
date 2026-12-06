import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/set.{type Set}
import gleam/string

pub fn parse(input: String) -> List(List(String)) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.map(string.to_graphemes)
}

pub fn get_coords(grid: List(List(String))) -> Set(#(Int, Int)) {
  list.index_fold(grid, set.new(), fn(acc, row, r) {
    list.index_fold(row, acc, fn(acc, cell, c) {
      case cell {
        "#" -> set.insert(acc, #(r, c))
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

pub fn is_squareable(
  corners: List(#(Int, Int)),
  coords: Set(#(Int, Int)),
) -> Bool {
  case corners {
    [p1, p2] -> {
      p1.0 != p2.0
      && p1.1 != p2.1
      && p1.0 - p2.0 == p1.1 - p2.1
      && set.contains(coords, #(p1.0, p2.1))
      && set.contains(coords, #(p2.0, p1.1))
    }
    _ -> False
  }
}

pub fn pt_1(input: List(List(String))) {
  let coords = get_coords(input)

  coords
  |> set.to_list
  |> list.combinations(2)
  |> list.filter(fn(combo) { is_squareable(combo, coords) })
  |> list.count(is_square)
}

pub fn pt_2(input: List(List(String))) {
  todo as "part 2 not implemented"
}
