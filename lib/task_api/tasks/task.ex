defmodule TaskApi.Tasks.Task do
  use Ecto.Schema
  import Ecto.Changeset

  schema "tasks" do
    field :title, :string
    field :description, :string
    field :status, :string
    field :priority, :string
    field :due_date, :date

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(task, attrs) do
    task
    |> cast(attrs, [:title, :description, :status, :priority, :due_date])
    |> validate_required([:title])
    |> validate_length(:title, min: 3, max: 100)
    |> validate_inclusion(:status, ["todo", "in_progress", "done"])
    |> validate_inclusion(:priority, ["low", "medium", "high"])
  end
end
