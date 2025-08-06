resource "unleash_project" "project_1" {
  id          = "one"
  name        = "First project"
  description = "My first project"
}

resource "unleash_project" "project_2" {
  id          = "second"
  name        = "Second project"
  description = "My second project"
}

resource "unleash_project" "project_3" {
  id          = "third"
  name        = "Third project"
  description = "My third project"
}

resource "unleash_project" "project_4" {
  id          = "fourth"
  name        = "Fourth project"
  description = "My fourth project"
}

resource "unleash_project" "project_5" {
  id          = "fifth"
  name        = "Fifth project"
  description = "My fifth project"
}

resource "unleash_environment" "space" {
  name = "outerspace"
  type = "vacuum"
}

resource "unleash_project_environment" "approvals" {
  project_id = unleash_project.project_1.id
  environment_name = unleash_environment.space.name
  enabled = true
}