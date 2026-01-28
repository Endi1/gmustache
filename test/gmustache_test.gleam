import gleeunit
import gleeunit/should
import gmustache

pub fn main() {
  gleeunit.main()
}

pub fn simple_substitution_test() {
  gmustache.render("Hello, {{name}}!", gmustache.context([#("name", "World")]))
  |> should.equal(Ok("Hello, World!"))
}

pub fn multiple_variables_test() {
  gmustache.render(
    "{{greeting}}, {{name}}!",
    gmustache.context([#("greeting", "Hi"), #("name", "Bob")]),
  )
  |> should.equal(Ok("Hi, Bob!"))
}

pub fn whitespace_in_tags_test() {
  gmustache.render("{{ name }}", gmustache.context([#("name", "Alice")]))
  |> should.equal(Ok("Alice"))
}

pub fn missing_variable_test() {
  gmustache.render("Hello, {{unknown}}!", gmustache.context([]))
  |> should.equal(Error(gmustache.MissingVariable("unknown")))
}

pub fn unclosed_tag_test() {
  gmustache.render("Hello, {{name", gmustache.context([#("name", "World")]))
  |> should.equal(Error(gmustache.UnclosedTag(7)))
}

pub fn no_variables_test() {
  gmustache.render("Plain text", gmustache.context([]))
  |> should.equal(Ok("Plain text"))
}
