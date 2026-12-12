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
  Equidistant(name: String, to: String, and: String)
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

pub fn upsert_coord(
  instructions: Dict(String, List(Instruction)),
  name: String,
  instruction: Instruction,
) {
  dict.upsert(instructions, name, fn(prev) {
    case prev {
      Some(x) -> list.append(x, [instruction])
      None -> [instruction]
    }
  })
}

pub fn parse_1(input: String) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.map(parse_instruction)
  // |> list.fold(dict.new(), fn(memo, ins) {
  //   case ins {
  //     Coordinate(name, _, _) -> dict.insert(memo, name, ins)
  //     Relative(name, _, _, _) -> dict.insert(memo, name, ins)
  //     Between(name, _, _) -> dict.insert(memo, name, ins)
  //     _ -> memo
  //   }
  // })
}

pub fn parse_2(input: String) {
  parse_1(input)
  |> list.fold(dict.new(), fn(memo, ins) {
    case ins {
      Coordinate(name, x, y) -> dict.insert(memo, name, [ins])
      Relative(name, to, dx, dy) -> {
        let inverse_ins = Relative(to, name, -dx, -dy)

        upsert_coord(memo, name, ins)
        |> upsert_coord(to, inverse_ins)
      }
      Between(name, from, to) -> {
        let from_ins = Equidistant(from, name, to)
        let to_ins = Equidistant(to, name, from)

        upsert_coord(memo, name, ins)
        |> upsert_coord(from, from_ins)
        |> upsert_coord(to, to_ins)
      }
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

pub fn pt_1(input: String) {
  parse_1(input)
  |> list.fold(dict.new(), fn(memo, ins) {
    case ins {
      Coordinate(name, _, _) -> dict.insert(memo, name, ins)
      Relative(name, _, _, _) -> dict.insert(memo, name, ins)
      Between(name, _, _) -> dict.insert(memo, name, ins)
      _ -> memo
    }
  })
  |> get_coord("SHOVEL")
}

// pub fn get_coord_result(
//   instructions: Dict(String, Instruction),
//   target: String,
// ) -> Result(#(Int, Int), Nil) {
//   use instruction <- result.try(dict.get(instructions, target))
//   case instruction {
//     Coordinate(_, x, y) -> Ok(#(x, y))
//     Relative(_, to, x, y) -> {
//       use to_coords <- result.try(get_coord_result(instructions, to))
//       Ok(add(to_coords, #(x, y)))
//     }
//     Between(_, from, to) -> {
//       use from_coords <- result.try(get_coord_result(instructions, from))
//       use to_coords <- result.try(get_coord_result(instructions, to))
//       Ok(middle(from_coords, to_coords))
//     }
//     Unknown -> Error(Nil)
//   }
// }

// pub fn get_coord_map(
//   instructions: Dict(String, Instruction),
//   target: String,
// ) -> Dict(String, Instruction) {
//   case dict.get(instructions, target) {
//     Ok(Coordinate(name, x, y)) -> instructions
//     Ok(Relative(name, to, x, y)) -> {
//       case get_coord_result(instructions, to) {
//         Ok(to_coords) -> {
//           let new_coords = add(to_coords, #(x, y))

//           get_coord_map(instructions, to)
//           |> dict.insert(to, Coordinate(to, to_coords.0, to_coords.1))
//           |> dict.insert(name, Coordinate(name, new_coords.0, new_coords.1))
//         }
//         _ -> {
//           let new_coords = add(get_coord, #(-x, -y))

//           get_coord_map(instructions, to)
//           |> dict.insert(to, Coordinate(to, to_coords.0, to_coords.1))
//           |> dict.insert(name, Coordinate(name, new_coords.0, new_coords.1))
//         }
//       }
//     }
//     Ok(Between(name, from, to)) -> {
//       let from_coords = get_coord_result(instructions, from)
//       let to_coords = get_coord_result(instructions, to)
//       let new_coords = middle(from_coords, to_coords)

//       instructions
//       |> get_coord_map(from)
//       |> get_coord_map(to)
//       |> dict.insert(from, Coordinate(from, from_coords.0, from_coords.1))
//       |> dict.insert(to, Coordinate(to, to_coords.0, to_coords.1))
//       |> dict.insert(name, Coordinate(name, new_coords.0, new_coords.1))
//     }
//     _ -> instructions
//   }
// }

pub fn pt_2(input: String) {
  parse_2(input)
}
