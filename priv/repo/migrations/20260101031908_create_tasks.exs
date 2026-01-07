defmodule TaskApi.Repo.Migrations.CreateTasks do
  use Ecto.Migration

  def change do
    create table(:tasks) do
      add :title, :string
      add :description, :text
      add :status, :string
      add :priority, :string
      add :due_date, :date

      timestamps(type: :utc_datetime)
    end
  end
end
