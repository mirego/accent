defmodule Accent.ProjectUpdater do
  @moduledoc false
  import Canada, only: [can?: 2]
  import Ecto.Changeset, only: [cast: 3, validate_required: 2]

  alias Accent.Repo

  @optional_fields ~w(name main_color logo font_family)a

  def update(project: project, params: params, user: user) do
    project
    |> cast_changeset(params, user)
    |> Repo.update()
  end

  def cast_changeset(schema, params, user) do
    fields =
      if can?(user, locked_file_operations(schema)) do
        [:locked_file_operations | @optional_fields]
      else
        @optional_fields
      end

    schema
    |> cast(params, fields)
    |> validate_required([:font_family])
  end
end
