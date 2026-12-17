defmodule AccentTest.GraphQL.Requests.Projects do
  @moduledoc false
  use Accent.RepoCase, async: true

  alias Accent.Collaborator
  alias Accent.GraphQL.Schema
  alias Accent.Language
  alias Accent.Project
  alias Accent.Repo
  alias Accent.Revision
  alias Accent.Translation
  alias Accent.User

  @update_project """
  mutation ($id: ID!, $fontFamily: ProjectFontFamily) {
    updateProject(id: $id, name: "Updated project", mainColor: "#f00", fontFamily: $fontFamily) {
      project {
        fontFamily
      }
      errors
    }
  }
  """

  setup do
    user = Factory.insert(User)
    french_language = Factory.insert(Language)

    project =
      Factory.insert(Project,
        font_family: :accent,
        last_synced_at: DateTime.from_naive!(~N[2017-01-01T00:00:00], "Etc/UTC")
      )

    user = %{user | permissions: %{project.id => "admin"}}

    Factory.insert(Collaborator, project_id: project.id, user_id: user.id, role: "admin")
    revision = Factory.insert(Revision, language_id: french_language.id, project_id: project.id, master: true)

    {:ok, [user: user, project: project, language: french_language, revision: revision]}
  end

  test "list projects", %{user: user, project: project, revision: revision} do
    Factory.insert(Translation, revision_id: revision.id, key: "A", conflicted: true)
    Factory.insert(Translation, revision_id: revision.id, key: "B", conflicted: true)
    Factory.insert(Translation, revision_id: revision.id, key: "C", conflicted: false)

    {:ok, data} =
      Absinthe.run(
        """
        query {
          viewer {
            projects {
              entries {
                id
                name
                lastSyncedAt
              }
            }
          }
        }
        """,
        Schema,
        context: %{conn: %Plug.Conn{assigns: %{current_user: user}}}
      )

    assert get_in(data, [:data, "viewer", "projects", "entries", Access.at(0), "id"]) === project.id
    assert get_in(data, [:data, "viewer", "projects", "entries", Access.at(0), "name"]) === project.name

    assert get_in(data, [:data, "viewer", "projects", "entries", Access.at(0), "lastSyncedAt"]) ===
             "2017-01-01T00:00:00Z"
  end

  test "create a project with the system font", %{user: user, language: language} do
    {:ok, result} =
      Absinthe.run(
        """
        mutation ($languageId: ID!) {
          createProject(name: "System font", mainColor: "#f00", languageId: $languageId, fontFamily: SYSTEM) {
            project {
              id
              fontFamily
            }
          }
        }
        """,
        Schema,
        variables: %{"languageId" => language.id},
        context: %{conn: %Plug.Conn{assigns: %{current_user: user}}}
      )

    assert %{data: %{"createProject" => %{"project" => %{"id" => id, "fontFamily" => "SYSTEM"}}}} = result
    assert Repo.get!(Project, id).font_family == :system
  end

  test "update the font and preserve it when omitted from a later update", %{user: user, project: project} do
    assert {:ok, %{data: %{"updateProject" => %{"project" => %{"fontFamily" => "SYSTEM"}, "errors" => nil}}}} =
             update_project(user, %{"id" => project.id, "fontFamily" => "SYSTEM"})

    assert {:ok, %{data: %{"updateProject" => %{"project" => %{"fontFamily" => "SYSTEM"}, "errors" => nil}}}} =
             update_project(user, %{"id" => project.id})

    assert Repo.reload!(project).font_family == :system
  end

  test "reject unsupported or null fonts", %{user: user, project: project} do
    assert {:ok, %{errors: [_error]}} = update_project(user, %{"id" => project.id, "fontFamily" => "UNSUPPORTED"})

    assert {:ok, %{data: %{"updateProject" => %{"project" => nil, "errors" => ["unprocessable_entity"]}}}} =
             update_project(user, %{"id" => project.id, "fontFamily" => nil})

    assert Repo.reload!(project).font_family == :accent
  end

  test "a translator cannot change the font", %{project: project} do
    translator = Factory.insert(User)
    translator = %{translator | permissions: %{project.id => "translator"}}

    assert {:ok, %{data: %{"updateProject" => nil}}} =
             update_project(translator, %{"id" => project.id, "fontFamily" => "SYSTEM"})

    assert Repo.reload!(project).font_family == :accent
  end

  defp update_project(user, variables) do
    Absinthe.run(@update_project, Schema,
      variables: variables,
      context: %{conn: %Plug.Conn{assigns: %{current_user: user}}}
    )
  end
end
