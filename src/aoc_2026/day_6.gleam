import gleam/bool
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/set.{type Set}
import gleam/string

pub fn parse(input: String) -> List(List(Int)) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.flat_map(parse_connection)
}

pub fn parse_connection(input: String) -> List(List(Int)) {
  let nums =
    input
    |> string.split("-")

  let start =
    int.parse(list.first(nums) |> result.unwrap("")) |> result.unwrap(0)

  let ends =
    nums
    |> list.last
    |> result.unwrap("")
    |> string.split(",")
    |> list.map(int.parse)
    |> list.map(fn(r) { result.unwrap(r, 0) })

  list.map(ends, fn(end) { [start, end] })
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

pub fn get_middle(connections: List(List(Int))) -> List(Int) {
  let middle =
    connections
    |> list.flatten
    |> frequencies
    |> dict.filter(fn(_, value) { value == 4 })
    |> dict.keys
  case list.length(middle) {
    1 -> middle
    _ ->
      get_middle(
        list.filter(connections, keeping: fn(connection) {
          list.fold(connection, True, fn(memo, light) {
            memo && list.contains(middle, light)
          })
        }),
      )
  }
}

pub fn pt_1(connections: List(List(Int))) {
  get_middle(connections)
}

pub fn pt_2(input: List(List(Int))) {
  todo as "part 2 not implemented"
}
