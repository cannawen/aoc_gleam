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
  Relative(name: String, ins: String, x: Int, y: Int)
  Between(name: String, a: String, b: String)
  Unknown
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

pub fn parse_between(instr: String) -> Result(Instruction, Nil) {
  use #(name, between) <- result.try(string.split_once(instr, " is between "))
  use #(from, to) <- result.try(string.split_once(between, " and "))
  Ok(Between(name, from, to))
}

pub fn parse_coordinate(instr: String) {
  use #(name, coords) <- result.try(string.split_once(instr, " is at "))
  use #(x_str, y_str) <- result.try(string.split_once(coords, ","))
  use x <- result.try(int.parse(x_str))
  use y <- result.try(int.parse(y_str))
  Ok(Coordinate(name, x, y))
}

pub fn parse_relative(instr: String) {
  use #(name, rest) <- result.try(string.split_once(instr, " is "))
  use #(coords, relative) <- result.try(string.split_once(rest, " from "))
  use #(x_str, y_str) <- result.try(string.split_once(coords, ","))
  use x <- result.try(int.parse(x_str))
  use y <- result.try(int.parse(y_str))
  Ok(Relative(name, relative, x, y))
}

pub fn parse(input: String) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.map(parse_instruction)
  |> list.map(fn(ins) { result.unwrap(ins, Unknown) })
}

pub fn pt_1(input: List(Instruction)) {
  input
}

pub fn pt_2(input: List(Instruction)) {
  todo
}
