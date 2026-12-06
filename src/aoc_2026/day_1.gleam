import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/order.{type Order}
import gleam/string

pub fn parse(input: String) -> List(Int) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.filter_map(int.parse)
}

pub fn pt_1(input: List(Int)) -> Int {
  multiply_top_3_with_comparator(input, fn(a, b) { int.compare(b.1, a.1) })
}

pub fn pt_2(input: List(Int)) -> Int {
  multiply_top_3_with_comparator(input, fn(a, b) { int.compare(a.1, b.1) })
}

pub fn multiply_top_3_with_comparator(
  input: List(Int),
  comparator: fn(#(Int, Int), #(Int, Int)) -> Order,
) -> Int {
  input
  |> frequencies
  |> dict.to_list
  |> list.sort(comparator)
  |> list.take(3)
  |> list.map(fn(pair) { pair.0 })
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
