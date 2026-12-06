import gleam/int
import gleam/list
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
  todo as "part 2 not implemented"
}
