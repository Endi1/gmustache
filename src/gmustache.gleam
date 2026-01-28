import gleam/dict.{type Dict}
import gleam/string

pub type TemplateError {
  MissingVariable(name: String)
  UnclosedTag(position: Int)
}

pub fn render(
  template: String,
  context: Dict(String, String),
) -> Result(String, TemplateError) {
  parse_and_render(template, context, "", 0)
}

fn parse_and_render(
  remaining: String,
  context: Dict(String, String),
  acc: String,
  position: Int,
) -> Result(String, TemplateError) {
  case string.split_once(remaining, "{{") {
    Error(Nil) -> Ok(acc <> remaining)

    Ok(#(before, after_open)) -> {
      let new_position = position + string.length(before) + 2

      case string.split_once(after_open, "}}") {
        Error(Nil) -> Error(UnclosedTag(position: new_position - 2))

        Ok(#(var_name, after_close)) -> {
          let trimmed_name = string.trim(var_name)

          case dict.get(context, trimmed_name) {
            Error(Nil) -> Error(MissingVariable(name: trimmed_name))

            Ok(value) -> {
              let new_acc = acc <> before <> value
              let new_pos = new_position + string.length(var_name) + 2
              parse_and_render(after_close, context, new_acc, new_pos)
            }
          }
        }
      }
    }
  }
}

pub fn context(pairs: List(#(String, String))) -> Dict(String, String) {
  dict.from_list(pairs)
}
