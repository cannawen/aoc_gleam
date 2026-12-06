import gleam/int
import gleam/list
import gleam/string

pub fn parse(input: String) -> List(Int) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.filter_map(int.parse)
}

pub fn pt_1(input: List(Int)) -> Int {
  list.fold(input, 0, int.add)
}

pub fn pt_2(input: List(Int)) -> Int {
  list.length(input)
}
