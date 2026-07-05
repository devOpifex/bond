SkillCreate <- S7::new_class(
  "SkillCreate",
  package = "bond",
  properties = list(
    files = S7::class_list
  )
)

Skill <- S7::new_class(
  "Skill",
  package = "bond"
)

#' Create
#'
#' Create a new object.
#'
#' @param x A [Client].
#' @param object An object to create.
#' @param ... Passed to methods.
#'
#' @export
create_skill <- S7::new_generic("create_skill", c("x", "object"))

skills_list <- S7::new_generic("skills_list", "x")
