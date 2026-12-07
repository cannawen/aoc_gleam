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

pub fn create_graph(connections: List(List(Int))) -> Dict(Int, Set(Int)) {
  list.fold(connections, dict.new(), fn(memo, connection) {
    let start = list.first(connection) |> result.unwrap(0)
    let end = list.last(connection) |> result.unwrap(0)

    memo
    |> dict.upsert(start, fn(existing) {
      case existing {
        None -> set.new() |> set.insert(end)
        Some(prev) -> set.insert(prev, end)
      }
    })
    |> dict.upsert(end, fn(existing) {
      case existing {
        None -> set.new() |> set.insert(start)
        Some(prev) -> set.insert(prev, start)
      }
    })
  })
}

pub fn shortest_path(
  graph: Dict(Int, Set(Int)),
  to_visit: List(Int),
  goal: Int,
  visited: List(Int),
) {
  let next_visit = list.first(to_visit) |> result.unwrap(0)
  case next_visit == goal {
    True -> visited
    False ->
      case list.contains(visited, next_visit) {
        True -> []
        False -> {
          let visited = list.append(visited, [next_visit])
          let new_destinations =
            dict.get(graph, next_visit)
            |> result.unwrap(set.new())
            |> set.to_list

          shortest_path(
            graph,
            list.append(to_visit, new_destinations),
            goal,
            visited,
          )
        }
      }
  }
}

pub fn pt_1(connections: List(List(Int))) {
  let corners =
    connections
    |> list.flatten
    |> frequencies
    |> dict.filter(fn(_, value) { value == 2 })
    |> dict.keys

  let first_corner = list.first(corners) |> result.unwrap(0)

  let graph = create_graph(connections)

  let paths_to_first_corner =
    list.rest(corners)
    |> result.unwrap([])
    |> list.map(fn(subsequent_corner) {
      shortest_path(graph, [first_corner], subsequent_corner, list.new())
    })
}

pub fn pt_2(input: List(List(Int))) {
  todo as "part 2 not implemented"
}
