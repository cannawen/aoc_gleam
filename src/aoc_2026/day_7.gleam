import gleam/bool
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/set.{type Set}
import gleam/string

pub type Instruction {
  Coordinate(name: String, x: Int, y: Int)
  Relative(name: String, to: String, x: Int, y: Int)
  Between(name: String, a: String, b: String)
  Unknown
}

pub fn parse_instruction(instruction: String) -> Instruction {
  [parse_between, parse_coordinate, parse_relative]
  |> list.find_map(fn(parser) { parser(instruction) })
  |> result.unwrap(Unknown)
}

pub fn parse_between(instr: String) -> Result(Instruction, Nil) {
  use #(name, between) <- result.try(string.split_once(instr, " is between "))
  use #(from, to) <- result.try(string.split_once(between, " and "))
  Ok(Between(name, from, to))
}

pub fn parse_coordinate(instr: String) -> Result(Instruction, Nil) {
  use #(name, coords) <- result.try(string.split_once(instr, " is at "))
  use #(x_str, y_str) <- result.try(string.split_once(coords, ","))
  use x <- result.try(int.parse(x_str))
  use y <- result.try(int.parse(y_str))
  Ok(Coordinate(name, x, y))
}

pub fn parse_relative(instr: String) -> Result(Instruction, Nil) {
  use #(name, rest) <- result.try(string.split_once(instr, " is "))
  use #(coords, to) <- result.try(string.split_once(rest, " from "))
  use #(x_str, y_str) <- result.try(string.split_once(coords, ","))
  use x <- result.try(int.parse(x_str))
  use y <- result.try(int.parse(y_str))
  Ok(Relative(name, to, x, y))
}

pub fn parse(input: String) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.map(parse_instruction)
  |> list.fold(dict.new(), fn(memo, ins) {
    case ins {
      Coordinate(name, _, _) -> dict.insert(memo, name, ins)
      Relative(name, _, _, _) -> dict.insert(memo, name, ins)
      Between(name, _, _) -> dict.insert(memo, name, ins)
      _ -> memo
    }
  })
}

pub fn add(a: #(Int, Int), b: #(Int, Int)) {
  #(a.0 + b.0, a.1 + b.1)
}

pub fn middle(a: #(Int, Int), b: #(Int, Int)) {
  #({ a.0 + b.0 } / 2, { a.1 + b.1 } / 2)
}

pub fn get_coord(instructions: Dict(String, Instruction), target: String) {
  case dict.get(instructions, target) {
    Ok(Coordinate(_, x, y)) -> #(x, y)
    Ok(Relative(_, to, x, y)) -> add(get_coord(instructions, to), #(x, y))
    Ok(Between(_, from, to)) ->
      middle(get_coord(instructions, from), get_coord(instructions, to))
    _ -> #(-1, -1)
  }
}

pub fn pt_1(input: Dict(String, Instruction)) {
  get_coord(input, "SHOVEL")
}

pub fn get_coord_map(
  instructions: Dict(String, Instruction),
  target: String,
) -> Dict(String, Instruction) {
  case dict.get(instructions, target) {
    Ok(Coordinate(name, x, y)) -> instructions
    Ok(Relative(name, to, x, y)) -> {
      let to_coords = get_coord(instructions, to)
      instructions
      |> dict.insert(to, to_coords)
      |> dict.insert(name, add(to_coords, #(x, y)))
    }
    Ok(Between(name, from, to)) -> {
      let from_coords = get_coord(instructions, from)
      let to_coords = get_coord(instructions, to)
      instructions
      |> dict.insert(from, from_coords)
      |> dict.insert(to, to_coords)
      |> dict.insert(name, middle(from_coords, to_coords))
    }
    _ -> instructions
  }
}

pub fn pt_2(input: Dict(String, Instruction)) {
  get_coord_map(input, "X")
}
