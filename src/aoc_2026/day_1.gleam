import gleam/int
import gleam/list
import gleam/string
import gleam/dict.{type Dict}
import gleam/option.{None, Some}

pub fn parse(input: String) -> List(Int) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.filter_map(int.parse)
}

pub fn pt_1(input: List(Int)) -> Int {
  input
  |> frequencies
  |> dict.to_list
  |> list.sort(fn(a, b) { int.compare(b.1, a.1) })
  |> list.take(3)
  |> list.map(fn(pair) {pair.0})
  |> list.fold(1, int.multiply)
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

pub fn pt_2(input: List(Int)) -> Int {
    input
  |> frequencies
  |> dict.to_list
  |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
  |> list.take(3)
  |> list.map(fn(pair) {pair.0})
  |> list.fold(1, int.multiply)
}
