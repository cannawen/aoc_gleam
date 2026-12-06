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
  |> list.length
}

pub fn is_degenerate_squareable(
  corners: List(#(Int, Int)),
  coords: Set(#(Int, Int)),
) -> Bool {
  case corners {
    [p1, p2] -> {
      let x_diff = p2.0 - p1.0
      let y_diff = p2.1 - p1.1

      set.contains(coords, #(p1.0 + y_diff, p1.1 - x_diff))
      && set.contains(coords, #(p2.0 + y_diff, p2.1 - x_diff))
    }
    _ -> False
  }
}

pub fn pt_2(input: List(List(String))) {
  let coords = get_coords(input)

  coords
  |> set.to_list
  |> list.combinations(2)
  |> list.map(fn(pairs) { list.sort(pairs, fn(a, b) { int.compare(a.0, b.0) }) })
  |> list.filter(fn(pairs) {
    case pairs {
      [p1, p2] -> p1.1 < p2.1 && p1.0 != p2.0 && p1.1 != p2.1
      _ -> False
    }
  })
  |> list.filter(fn(combo) { is_degenerate_squareable(combo, coords) })
  |> list.length
  |> int.add(pt_1(input))
}
