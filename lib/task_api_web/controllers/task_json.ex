defmodule TaskApiWeb.TaskJSON do
  alias TaskApi.Tasks.Task

  @doc """
  Renders a list of tasks or paginated list of tasks.
  """
  def index(%{tasks: tasks}) do
    %{data: for(task <- tasks, do: data(task))}
  end

  def index(%{result: %{data: tasks, metadata: metadata}}) do
    %{
      data: for(task <- tasks, do: data(task)),
      metadata: metadata
    }
  end

  @doc """
  Renders a single task.
  """
  def show(%{task: task}) do
    %{data: data(task)}
  end

  defp data(%Task{} = task) do
    %{
      id: task.id,
      title: task.title,
      description: task.description,
      status: task.status,
      priority: task.priority,
      due_date: task.due_date
    }
  end
end
