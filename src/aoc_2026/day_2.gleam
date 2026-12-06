import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/string

pub fn char_to_int(char: String) -> Int {
  case char {
    "r" -> 0
    "o" -> 1
    "y" -> 2
    "g" -> 3
    "b" -> 4
    "v" -> 5
    _ -> -1
  }
}

fn forward_distance(from: Int, to: Int) -> Int {
  case int.modulo(to - from, 6) {
    Ok(0) -> 6
    Ok(dist) -> dist
    Error(_) -> 0
    // Only happens if size == 0
  }
}

pub fn parse(input: String) -> List(Int) {
  input
  |> string.trim
  |> string.to_graphemes
  |> list.map(char_to_int)
}

pub fn pt_1(input: List(Int)) {
  list.fold(input, #(0, 0), fn(memo, i) {
    let #(prev, acc) = memo
    #(i, acc + forward_distance(prev, i))
  }).1
}

pub fn pt_2(input: List(Int)) {
  frequencies(input)
  |> dict.to_list
  |> list.sort(fn(a, b) { int.compare(a.0, b.0) })
  |> list.map(fn(pair) { pair.1 })
  |> list.fold(0, int.add)
  |> int.multiply(6)
  |> int.add(5 + 4 + 3 + 2 + 1)
}

pub fn frequencies(input: List(Int)) -> Dict(Int, Int) {
  list.fold(input, dict.new(), fn(counts, n) {
    dict.upsert(counts, n, fn(existing) {
      case existing {
        Some(count) -> count + 1
        None -> 1
      }
    })
  })
}
