import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/order.{type Order}
import gleam/result
import gleam/string
import gleam/yielder

pub type BarcodeColor {
  BarcodeColor(value: String)
}

pub fn matches(a: BarcodeColor, b: BarcodeColor) -> Bool {
  case a.value, b.value {
    "?", _ | _, "?" -> True
    x, y -> x == y
  }
}

pub fn parse1(input: String) -> List(List(BarcodeColor)) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.map(string.to_graphemes)
  |> list.map(fn(barcode) { list.map(barcode, BarcodeColor) })
}

pub fn parse2(input: String) -> List(BarcodeColor) {
  input
  |> string.trim
  |> string.replace("\n", "")
  |> string.to_graphemes
  |> fn(barcode) { list.map(barcode, BarcodeColor) }
}

pub fn minimal_instruction_length(barcode: List(BarcodeColor)) -> Int {
  yielder.range(from: 1, to: list.length(barcode))
  |> yielder.find(fn(i) {
    barcode
    |> partition_barcode(i)
    |> list.transpose
    |> list.all(barcode_all_same_color)
  })
  |> result.unwrap(or: list.length(barcode))
}

pub fn barcode_all_same_color(barcode: List(BarcodeColor)) -> Bool {
  barcode
  |> list.filter(fn(color) { color != BarcodeColor("?") })
  |> list.unique
  |> list.length
  <= 1
}

pub fn partition_barcode(
  barcode: List(BarcodeColor),
  partition: Int,
) -> List(List(BarcodeColor)) {
  let pad_count = case list.length(barcode) % partition {
    0 -> 0
    remainder -> partition - remainder
  }
  barcode
  |> list.append(list.repeat(BarcodeColor("?"), times: pad_count))
  |> list.sized_chunk(into: partition)
}

pub fn pt_1(input: String) {
  input
  |> parse1
  |> list.map(minimal_instruction_length)
  |> list.fold(0, int.add)
}

pub fn pt_2(input: String) {
  input
  |> parse2
  |> minimal_instruction_length
}
