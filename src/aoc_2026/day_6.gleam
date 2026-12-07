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
  |> list.first
  |> result.unwrap(0)
}

pub fn find_connected_lights(
  connections: List(List(Int)),
  count: Int,
) -> List(Int) {
  connections
  |> list.flatten
  |> frequencies
  |> dict.filter(fn(_, value) { value == count })
  |> dict.keys
}

pub fn filter_lights(
  connections: List(List(Int)),
  valid_lights: List(Int),
) -> List(List(Int)) {
  list.filter(connections, keeping: fn(connection) {
    let light1 = list.first(connection) |> result.unwrap(0)
    let light2 = list.last(connection) |> result.unwrap(0)
    list.contains(valid_lights, light1) && list.contains(valid_lights, light2)
  })
}

pub fn find_layer(
  connections: List(List(Int)),
  light: Int,
  layers_peeled: Int,
) -> Int {
  let middle = find_connected_lights(connections, 4)
  case list.contains(middle, light) {
    False -> layers_peeled
    _ ->
      find_layer(filter_lights(connections, middle), light, layers_peeled + 1)
  }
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

// pub fn filter_graph(
//   graph: Dict(Int, Set(Int)),
//   remove: List(Int),
// ) -> Dict(Int, Set(Int)) {
//   list.fold(remove, graph, fn(memo, light) {
//     let connections = dict.get(memo, light) |> result.unwrap(set.new())

//     let new_graph = dict.delete(memo, light)

//     connections
//     |> set.to_list
//     |> list.reduce(new_graph, fn(memo, connection_light) {
//       dict.get(new_graph, connection_light)
//     })

//   })
// }

pub fn reconstruct_grid(
  frontiers: List(#(Int, Int, Int)),
  graph: Dict(Int, Set(Int)),
) {
  list.map(frontiers, fn(frontier) { dict.get(graph, frontier.2) })
}

pub fn peel(connections: List(List(Int)), graph: Dict(Int, Set(Int))) {
  let corners_4 = find_connected_lights(connections, 2)
  let sides_4_n = find_connected_lights(connections, 3)
  let middle_n_by_n = find_connected_lights(connections, 4)
}

pub fn shortest_path(
  graph: Dict(Int, Set(Int)),
  to_visit: List(Int),
  goal: Int,
  visited: List(Int),
) {
  case to_visit {
    [] -> []
    [next_visit, ..rest] -> {
      use <- bool.guard(when: next_visit == goal, return: visited)
      use <- bool.lazy_guard(
        when: list.contains(visited, next_visit),
        return: fn() { shortest_path(graph, rest, goal, visited) },
      )

      let visited = list.append(visited, [next_visit])
      let new_destinations =
        dict.get(graph, next_visit)
        |> result.unwrap(set.new())
        |> set.to_list

      shortest_path(graph, list.append(rest, new_destinations), goal, visited)
    }
  }
}

pub fn pt_2(input: List(List(Int))) {
  let graph = create_graph(input)

  [#(0, 0, pt_1(input))]
  |> reconstruct_grid(graph)
}
