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

pub fn create_graph(connections: List(List(Int))) -> Dict(Int, List(Int)) {
  list.fold(connections, dict.new(), fn(memo, connection) {
    let start = list.first(connection) |> result.unwrap(0)
    let end = list.last(connection) |> result.unwrap(0)

    memo
    |> dict.upsert(start, fn(existing) {
      case existing {
        None -> [end]
        Some(prev) -> list.append(prev, [end])
      }
    })
    |> dict.upsert(end, fn(existing) {
      case existing {
        None -> [start]
        Some(prev) -> list.append(prev, [start])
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

pub fn reconstruct_grid(connections: List(List(Int))) {
  let graph = create_graph(connections)

  let corners_4 = find_connected_lights(connections, 2)
  let sides_4_n = find_connected_lights(connections, 3)
  let middle_n_by_n = find_connected_lights(connections, 4)

  let top_left_corner = list.first(corners_4) |> result.unwrap(0)

  let paths_to_top_left =
    list.rest(corners_4)
    |> result.unwrap([])
    |> list.map(fn(subsequent_corner) {
      shortest_path(
        graph,
        [[top_left_corner]],
        subsequent_corner,
        set.from_list(middle_n_by_n),
      )
    })
    |> list.sort(fn(a, b) { int.compare(list.length(b), list.length(a)) })

  let bottom_right_corner =
    paths_to_top_left
    |> list.first
    |> result.unwrap([])
    |> list.last
    |> result.unwrap(0)

  let remaining_corners =
    list.filter(corners_4, fn(corner) {
      corner != bottom_right_corner && corner != top_left_corner
    })

  let top_right_corner = list.first(remaining_corners) |> result.unwrap(0)
  let bottom_left_corner = list.last(remaining_corners) |> result.unwrap(0)

  peel(
    connections,
    dict.new(),
    #(0, 0),
    top_left_corner,
    top_right_corner,
    bottom_right_corner,
    bottom_left_corner,
  )
}

pub fn peel(
  connections: List(List(Int)),
  position_map: Dict(Int, #(Int, Int)),
  layer_offset: #(Int, Int),
  top_left: Int,
  top_right: Int,
  bottom_right: Int,
  bottom_left: Int,
) {
  let position_map = dict.insert(position_map, top_left, layer_offset)

  case top_left == bottom_right {
    True -> position_map
    False -> {
      let graph = create_graph(connections)
      let middle_n_by_n = find_connected_lights(connections, 4)

      let grid_top =
        shortest_path(
          graph,
          [[top_left]],
          top_right,
          set.from_list(middle_n_by_n),
        )
        |> add_to_grid(position_map, #(0, 1))

      let grid_right =
        shortest_path(
          graph,
          [[top_right]],
          bottom_right,
          set.from_list(middle_n_by_n),
        )
        |> add_to_grid(grid_top, #(1, 0))

      let grid_bottom =
        shortest_path(
          graph,
          [[bottom_right]],
          bottom_left,
          set.from_list(middle_n_by_n),
        )
        |> add_to_grid(grid_right, #(0, -1))

      let grid_left =
        shortest_path(
          graph,
          [[bottom_left]],
          top_left,
          set.from_list(middle_n_by_n),
        )
        |> add_to_grid(grid_bottom, #(-1, 0))

      peel(
        filter_lights(connections, middle_n_by_n),
        grid_left,
        add(layer_offset, #(1, 1)),
        next_corner(graph, top_left),
        next_corner(graph, top_right),
        next_corner(graph, bottom_right),
        next_corner(graph, bottom_left),
      )
    }
  }
}

pub fn next_corner(graph: Dict(Int, List(Int)), top_left: Int) {
  let sets =
    dict.get(graph, top_left)
    |> result.unwrap([])
    |> list.map(fn(next) { dict.get(graph, next) |> result.unwrap([]) })
    |> list.map(set.from_list)
  set.intersection(
    list.first(sets) |> result.unwrap(set.new()),
    list.last(sets) |> result.unwrap(set.new()),
  )
  |> set.delete(top_left)
  |> set.to_list
  |> list.first
  |> result.unwrap(0)
}

pub fn add(a: #(Int, Int), b: #(Int, Int)) {
  #(a.0 + b.0, a.1 + b.1)
}

// assuming list.first(path) is a known coordinate in grid
pub fn add_to_grid(
  path: List(Int),
  grid: Dict(Int, #(Int, Int)),
  delta: #(Int, Int),
) {
  let coord =
    dict.get(grid, list.first(path) |> result.unwrap(0))
    |> result.unwrap(#(-1, -1))

  list.fold(path, #(coord, grid), fn(memo, node) {
    let #(last_coord, grid) = memo
    let new_coord = add(last_coord, delta)

    #(new_coord, dict.insert(grid, node, last_coord))
  }).1
}

pub fn shortest_path(
  graph: Dict(Int, List(Int)),
  queue: List(List(Int)),
  goal: Int,
  seen: Set(Int),
) {
  case queue {
    [] -> []
    [path, ..rest] -> {
      case path {
        [] -> shortest_path(graph, rest, goal, seen)
        [currently_at, ..] -> {
          use <- bool.guard(
            when: currently_at == goal,
            return: list.reverse(path),
          )
          use <- bool.lazy_guard(
            when: set.contains(seen, currently_at),
            return: fn() { shortest_path(graph, rest, goal, seen) },
          )
          let seen = set.insert(seen, currently_at)
          let next_paths =
            dict.get(graph, currently_at)
            |> result.unwrap([])
            |> list.filter(fn(dest) { !set.contains(seen, dest) })
            |> list.map(fn(dest) { [dest, ..path] })

          shortest_path(graph, list.append(rest, next_paths), goal, seen)
        }
      }
    }
  }
}

pub fn pt_2(input: List(List(Int))) {
  reconstruct_grid(input)
  |> translate_grid
  // |> dict.size
}

pub fn translate_grid(grid: Dict(Int, #(Int, Int))) {
  let one_coord = dict.get(grid, 1)
  let two_coord = dict.get(grid, 2)
  let three_coord = dict.get(grid, 3)
  let target_coord = dict.get(grid, 2026)
  #(one_coord, two_coord, three_coord, target_coord)
  // grid
}
