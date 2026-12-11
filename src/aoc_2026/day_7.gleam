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
  Relative(name: String, ins: Instruction, x: Int, y: Int)
  Between(name: String, a: Instruction, b: Instruction)
}

pub fn parse_instruction(instruction: String) {
  use <- bool.guard(
    when: string.contains(instruction, "is between"),
    return: parse_between(instruction),
  )
  use <- bool.guard(
    when: string.contains(instruction, "is at"),
    return: parse_coordinate(instruction),
  )
  parse_relative(instruction)
}

pub fn parse_between(instruction: String) {
  todo
}

pub fn parse_coordinate(instruction: String) {
  todo
}

pub fn parse_relative(instruction: String) {
  todo
}

pub fn parse(input: String) -> List(List(Int)) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.flat_map()
}

pub fn pt_1(input: String) {
  todo as "part 1 not implemented"
}

pub fn pt_2(input: String) {
  todo as "part 2 not implemented"
}
