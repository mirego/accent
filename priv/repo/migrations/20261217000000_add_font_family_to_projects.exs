defmodule Accent.Repo.Migrations.AddFontFamilyToProjects do
  @moduledoc false
  use Ecto.Migration

  def change do
    alter table(:projects) do
      add(:font_family, :string, default: "accent", null: false)
    end
  end
end
