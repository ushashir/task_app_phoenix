defmodule TaskApi.Tasks do
  @moduledoc """
  The Tasks context.
  """

  import Ecto.Query, warn: false
  alias TaskApi.Repo

  alias TaskApi.Tasks.Task

  @doc """
  Returns the list of tasks.

  ## Examples

      iex> list_tasks()
      [%Task{}, ...]

  """
  def list_tasks do
    Repo.all(Task)
  end

  @doc """
  Returns a paginated and filtered list of tasks.

  ## Options
    * `:page` - Page number (default: 1)
    * `:page_size` - Number of items per page (default: 10, max: 100)
    * `:status` - Filter by status
    * `:priority` - Filter by priority
    * `:search` - Search in title and description
    * `:sort_by` - Field to sort by (default: :inserted_at)
    * `:sort_order` - Sort order :asc or :desc (default: :desc)

  ## Examples

      iex> list_tasks_paginated(%{page: 1, page_size: 10})
      %{data: [%Task{}], metadata: %{page: 1, page_size: 10, total: 100, total_pages: 10}}

  """
  def list_tasks_paginated(params \\ %{}) do
    page = params[:page] || 1
    page = max(page, 1)

    page_size = params[:page_size] || 10
    page_size = min(max(page_size, 1), 100)

    query = build_query(params)

    total = Repo.aggregate(query, :count, :id)
    total_pages = ceil(total / page_size)

    offset = (page - 1) * page_size

    tasks =
      query
      |> apply_sorting(params)
      |> limit(^page_size)
      |> offset(^offset)
      |> Repo.all()

    %{
      data: tasks,
      metadata: %{
        page: page,
        page_size: page_size,
        total: total,
        total_pages: total_pages
      }
    }
  end

  defp build_query(params) do
    Task
    |> filter_by_status(params)
    |> filter_by_priority(params)
    |> filter_by_search(params)
  end

  defp filter_by_status(query, %{status: status}) when status != "" and not is_nil(status) do
    from t in query, where: t.status == ^status
  end
  defp filter_by_status(query, _), do: query

  defp filter_by_priority(query, %{priority: priority}) when priority != "" and not is_nil(priority) do
    from t in query, where: t.priority == ^priority
  end
  defp filter_by_priority(query, _), do: query

  defp filter_by_search(query, %{search: search}) when search != "" and not is_nil(search) do
    search_pattern = "%#{search}%"
    from t in query,
      where: ilike(t.title, ^search_pattern) or ilike(t.description, ^search_pattern)
  end
  defp filter_by_search(query, _), do: query

  defp apply_sorting(query, params) do
    sort_by = Map.get(params, :sort_by, :inserted_at)
    sort_order = Map.get(params, :sort_order, :desc)

    valid_sort_fields = [:id, :title, :status, :priority, :due_date, :inserted_at, :updated_at]

    sort_by = if sort_by in valid_sort_fields, do: sort_by, else: :inserted_at
    sort_order = if sort_order in [:asc, :desc], do: sort_order, else: :desc

    from t in query, order_by: [{^sort_order, field(t, ^sort_by)}]
  end

  @doc """
  Gets a single task.

  Raises `Ecto.NoResultsError` if the Task does not exist.

  ## Examples

      iex> get_task!(123)
      %Task{}

      iex> get_task!(456)
      ** (Ecto.NoResultsError)

  """
  def get_task!(id), do: Repo.get!(Task, id)

  @doc """
  Creates a task.

  ## Examples

      iex> create_task(%{field: value})
      {:ok, %Task{}}

      iex> create_task(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_task(attrs) do
    %Task{}
    |> Task.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a task.

  ## Examples

      iex> update_task(task, %{field: new_value})
      {:ok, %Task{}}

      iex> update_task(task, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_task(%Task{} = task, attrs) do
    task
    |> Task.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a task.

  ## Examples

      iex> delete_task(task)
      {:ok, %Task{}}

      iex> delete_task(task)
      {:error, %Ecto.Changeset{}}

  """
  def delete_task(%Task{} = task) do
    Repo.delete(task)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking task changes.

  ## Examples

      iex> change_task(task)
      %Ecto.Changeset{data: %Task{}}

  """
  def change_task(%Task{} = task, attrs \\ %{}) do
    Task.changeset(task, attrs)
  end
end
