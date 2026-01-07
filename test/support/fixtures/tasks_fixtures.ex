defmodule TaskApi.TasksFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `TaskApi.Tasks` context.
  """

  @doc """
  Generate a task.
  """
  def task_fixture(attrs \\ %{}) do
    {:ok, task} =
      attrs
      |> Enum.into(%{
        description: "some description",
        due_date: ~D[2025-12-31],
        priority: "medium",
        status: "todo",
        title: "some title"
      })
      |> TaskApi.Tasks.create_task()

    task
  end
end
