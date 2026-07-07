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

#' Create Skill
#'
#' Create a new skill.
#'
#' @param x A [Client].
#' @param object A `SkillCreate` object.
#' @param ... Passed to methods.
#'
#' @export
skill_create <- S7::new_generic("skill_create", c("x", "object"))

#' List Skills
#'
#' List skills.
#'
#' @param x A [Client].
#' @param ... Passed to methods.
#'
#' @export
skill_list <- S7::new_generic("skill_list", "x")

#' Get a Skill
#'
#' Get a skill.
#'
#' @param x A [Client].
#' @param ... Passed to methods.
#'
#' @export
skill_get <- S7::new_generic("skill_get", "x")

#' Delete a Skill
#'
#' Delete a skill.
#'
#' @param x A [Client].
#' @param ... Passed to methods.
#'
#' @export
skill_delete <- S7::new_generic("skill_delete", "x")
