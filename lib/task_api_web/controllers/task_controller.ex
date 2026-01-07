defmodule TaskApiWeb.TaskController do
  use TaskApiWeb, :controller
  use OpenApiSpex.ControllerSpecs

  alias TaskApi.Tasks
  alias TaskApi.Tasks.Task
  alias TaskApiWeb.Schemas.{TaskSchema, ErrorSchema}

  action_fallback TaskApiWeb.FallbackController

  tags ["tasks"]

  operation :index,
    summary: "List all tasks",
    description: "Returns a paginated and filtered list of tasks",
    parameters: [
      page: [
        in: :query,
        description: "Page number",
        type: :integer,
        example: 1
      ],
      page_size: [
        in: :query,
        description: "Number of items per page (max 100)",
        type: :integer,
        example: 10
      ],
      status: [
        in: :query,
        description: "Filter by status (todo, in_progress, done)",
        type: :string
      ],
      priority: [
        in: :query,
        description: "Filter by priority (low, medium, high)",
        type: :string
      ],
      search: [
        in: :query,
        description: "Search in title and description",
        type: :string
      ],
      sort_by: [
        in: :query,
        description: "Field to sort by (id, title, status, priority, due_date, inserted_at, updated_at)",
        type: :string
      ],
      sort_order: [
        in: :query,
        description: "Sort order (asc, desc)",
        type: :string
      ]
    ],
    responses: [
      ok: {"Tasks response", "application/json", TaskSchema.TasksPaginatedResponse}
    ]

  def index(conn, params) do
    query_params = %{
      page: parse_integer(params["page"]),
      page_size: parse_integer(params["page_size"]),
      status: params["status"],
      priority: params["priority"],
      search: params["search"],
      sort_by: parse_atom(params["sort_by"]),
      sort_order: parse_atom(params["sort_order"])
    }

    result = Tasks.list_tasks_paginated(query_params)
    render(conn, :index, result: result)
  end

  defp parse_integer(nil), do: nil
  defp parse_integer(value) when is_integer(value), do: value
  defp parse_integer(value) when is_binary(value) do
    case Integer.parse(value) do
      {int, _} -> int
      :error -> nil
    end
  end

  defp parse_atom(nil), do: nil
  defp parse_atom(value) when is_atom(value), do: value
  defp parse_atom(value) when is_binary(value) do
    try do
      String.to_existing_atom(value)
    rescue
      ArgumentError -> nil
    end
  end

  operation :create,
    summary: "Create a task",
    description: "Creates a new task",
    request_body: {"Task params", "application/json", TaskSchema.TaskRequest, required: true},
    responses: [
      created: {"Task created", "application/json", TaskSchema.TaskResponse},
      unprocessable_entity: {"Validation errors", "application/json", ErrorSchema.Error}
    ]

  def create(conn, %{"task" => task_params}) do
    with {:ok, %Task{} = task} <- Tasks.create_task(task_params) do
      conn
      |> put_status(:created)
      |> put_resp_header("location", ~p"/api/tasks/#{task}")
      |> render(:show, task: task)
    end
  end

  operation :show,
    summary: "Get a task",
    description: "Get a task by ID",
    parameters: [
      id: [in: :path, description: "Task ID", type: :integer, example: 1]
    ],
    responses: [
      ok: {"Task response", "application/json", TaskSchema.TaskResponse},
      not_found: {"Not found", "application/json", ErrorSchema.Error}
    ]

  def show(conn, %{"id" => id}) do
    task = Tasks.get_task!(id)
    render(conn, :show, task: task)
  end

  operation :update,
    summary: "Update a task",
    description: "Update a task by ID",
    parameters: [
      id: [in: :path, description: "Task ID", type: :integer, example: 1]
    ],
    request_body: {"Task params", "application/json", TaskSchema.TaskRequest, required: true},
    responses: [
      ok: {"Task updated", "application/json", TaskSchema.TaskResponse},
      not_found: {"Not found", "application/json", ErrorSchema.Error},
      unprocessable_entity: {"Validation errors", "application/json", ErrorSchema.Error}
    ]

  def update(conn, %{"id" => id, "task" => task_params}) do
    task = Tasks.get_task!(id)

    with {:ok, %Task{} = task} <- Tasks.update_task(task, task_params) do
      render(conn, :show, task: task)
    end
  end

  operation :delete,
    summary: "Delete a task",
    description: "Delete a task by ID",
    parameters: [
      id: [in: :path, description: "Task ID", type: :integer, example: 1]
    ],
    responses: [
      no_content: "Task deleted",
      not_found: {"Not found", "application/json", ErrorSchema.Error}
    ]

  def delete(conn, %{"id" => id}) do
    task = Tasks.get_task!(id)

    with {:ok, %Task{}} <- Tasks.delete_task(task) do
      send_resp(conn, :no_content, "")
    end
  end
end
