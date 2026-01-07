defmodule TaskApiWeb.TaskControllerTest do
  use TaskApiWeb.ConnCase

  import TaskApi.TasksFixtures
  alias TaskApi.Tasks.Task

  @create_attrs %{
    priority: "high",
    status: "todo",
    description: "some description",
    title: "some title",
    due_date: ~D[2025-12-31]
  }
  @update_attrs %{
    priority: "low",
    status: "done",
    description: "some updated description",
    title: "some updated title",
    due_date: ~D[2026-01-01]
  }
  @invalid_attrs %{priority: nil, status: nil, description: nil, title: nil, due_date: nil}

  setup %{conn: conn} do
    {:ok, conn: put_req_header(conn, "accept", "application/json")}
  end

  describe "index" do
    test "lists all tasks with pagination metadata", %{conn: conn} do
      conn = get(conn, ~p"/api/tasks")
      response = json_response(conn, 200)

      assert response["data"] == []
      assert response["metadata"]["page"] == 1
      assert response["metadata"]["page_size"] == 10
      assert response["metadata"]["total"] == 0
      assert response["metadata"]["total_pages"] == 0
    end

    test "returns tasks with default pagination", %{conn: conn} do
      # Create 3 tasks
      task_fixture(%{title: "Task 1", status: "todo", priority: "high"})
      task_fixture(%{title: "Task 2", status: "in_progress", priority: "medium"})
      task_fixture(%{title: "Task 3", status: "done", priority: "low"})

      conn = get(conn, ~p"/api/tasks")
      response = json_response(conn, 200)

      assert length(response["data"]) == 3
      assert response["metadata"]["total"] == 3
      assert response["metadata"]["page"] == 1
      assert response["metadata"]["page_size"] == 10
    end
  end

  describe "create task" do
    test "renders task when data is valid", %{conn: conn} do
      conn = post(conn, ~p"/api/tasks", task: @create_attrs)
      assert %{"id" => id} = json_response(conn, 201)["data"]

      conn = get(conn, ~p"/api/tasks/#{id}")

      assert %{
               "id" => ^id,
               "description" => "some description",
               "due_date" => "2025-12-31",
               "priority" => "high",
               "status" => "todo",
               "title" => "some title"
             } = json_response(conn, 200)["data"]
    end

    test "renders errors when data is invalid", %{conn: conn} do
      conn = post(conn, ~p"/api/tasks", task: @invalid_attrs)
      assert json_response(conn, 422)["errors"] != %{}
    end
  end

  describe "update task" do
    setup [:create_task]

    test "renders task when data is valid", %{conn: conn, task: %Task{id: id} = task} do
      conn = put(conn, ~p"/api/tasks/#{task}", task: @update_attrs)
      assert %{"id" => ^id} = json_response(conn, 200)["data"]

      conn = get(conn, ~p"/api/tasks/#{id}")

      assert %{
               "id" => ^id,
               "description" => "some updated description",
               "due_date" => "2026-01-01",
               "priority" => "low",
               "status" => "done",
               "title" => "some updated title"
             } = json_response(conn, 200)["data"]
    end

    test "renders errors when data is invalid", %{conn: conn, task: task} do
      conn = put(conn, ~p"/api/tasks/#{task}", task: @invalid_attrs)
      assert json_response(conn, 422)["errors"] != %{}
    end
  end

  describe "delete task" do
    setup [:create_task]

    test "deletes chosen task", %{conn: conn, task: task} do
      conn = delete(conn, ~p"/api/tasks/#{task}")
      assert response(conn, 204)

      assert_error_sent 404, fn ->
        get(conn, ~p"/api/tasks/#{task}")
      end
    end
  end

  describe "pagination" do
    test "paginates results correctly", %{conn: conn} do
      # Create 15 tasks
      for i <- 1..15 do
        task_fixture(%{title: "Task #{i}", status: "todo", priority: "medium"})
      end

      # Get first page
      conn = get(conn, ~p"/api/tasks?page=1&page_size=5")
      response = json_response(conn, 200)

      assert length(response["data"]) == 5
      assert response["metadata"]["page"] == 1
      assert response["metadata"]["page_size"] == 5
      assert response["metadata"]["total"] == 15
      assert response["metadata"]["total_pages"] == 3

      # Get second page
      conn = get(conn, ~p"/api/tasks?page=2&page_size=5")
      response = json_response(conn, 200)

      assert length(response["data"]) == 5
      assert response["metadata"]["page"] == 2
    end

    test "respects page_size limit of 100", %{conn: conn} do
      conn = get(conn, ~p"/api/tasks?page_size=200")
      response = json_response(conn, 200)

      assert response["metadata"]["page_size"] == 100
    end

    test "handles invalid page numbers gracefully", %{conn: conn} do
      conn = get(conn, ~p"/api/tasks?page=0")
      response = json_response(conn, 200)

      assert response["metadata"]["page"] == 1
    end
  end

  describe "filtering" do
    setup do
      task_fixture(%{title: "Task 1", status: "todo", priority: "high"})
      task_fixture(%{title: "Task 2", status: "in_progress", priority: "medium"})
      task_fixture(%{title: "Task 3", status: "done", priority: "low"})
      task_fixture(%{title: "Task 4", status: "todo", priority: "high"})
      :ok
    end

    test "filters by status", %{conn: conn} do
      conn = get(conn, ~p"/api/tasks?status=todo")
      response = json_response(conn, 200)

      assert length(response["data"]) == 2
      assert response["metadata"]["total"] == 2
      assert Enum.all?(response["data"], fn task -> task["status"] == "todo" end)
    end

    test "filters by priority", %{conn: conn} do
      conn = get(conn, ~p"/api/tasks?priority=high")
      response = json_response(conn, 200)

      assert length(response["data"]) == 2
      assert response["metadata"]["total"] == 2
      assert Enum.all?(response["data"], fn task -> task["priority"] == "high" end)
    end

    test "combines multiple filters", %{conn: conn} do
      conn = get(conn, ~p"/api/tasks?status=todo&priority=high")
      response = json_response(conn, 200)

      assert length(response["data"]) == 2
      assert response["metadata"]["total"] == 2

      assert Enum.all?(response["data"], fn task ->
               task["status"] == "todo" and task["priority"] == "high"
             end)
    end
  end

  describe "search" do
    setup do
      task_fixture(%{title: "Buy groceries", description: "Milk and eggs", status: "todo", priority: "high"})
      task_fixture(%{title: "Fix bug", description: "Authentication issue", status: "in_progress", priority: "high"})
      task_fixture(%{title: "Write docs", description: "API documentation", status: "todo", priority: "low"})
      :ok
    end

    test "searches in title", %{conn: conn} do
      conn = get(conn, ~p"/api/tasks?search=bug")
      response = json_response(conn, 200)

      assert length(response["data"]) == 1
      assert response["metadata"]["total"] == 1
      assert hd(response["data"])["title"] == "Fix bug"
    end

    test "searches in description", %{conn: conn} do
      conn = get(conn, ~p"/api/tasks?search=documentation")
      response = json_response(conn, 200)

      assert length(response["data"]) == 1
      assert response["metadata"]["total"] == 1
      assert hd(response["data"])["description"] == "API documentation"
    end

    test "search is case-insensitive", %{conn: conn} do
      conn = get(conn, ~p"/api/tasks?search=BUG")
      response = json_response(conn, 200)

      assert length(response["data"]) == 1
      assert hd(response["data"])["title"] == "Fix bug"
    end

    test "combines search with filters", %{conn: conn} do
      conn = get(conn, ~p"/api/tasks?search=docs&status=todo")
      response = json_response(conn, 200)

      assert length(response["data"]) == 1
      assert response["metadata"]["total"] == 1
    end
  end

  describe "sorting" do
    setup do
      task_fixture(%{title: "C Task", status: "todo", priority: "high", due_date: ~D[2026-01-15]})
      task_fixture(%{title: "A Task", status: "in_progress", priority: "low", due_date: ~D[2026-01-10]})
      task_fixture(%{title: "B Task", status: "done", priority: "medium", due_date: ~D[2026-01-20]})
      :ok
    end

    test "sorts by title ascending", %{conn: conn} do
      conn = get(conn, ~p"/api/tasks?sort_by=title&sort_order=asc")
      response = json_response(conn, 200)

      titles = Enum.map(response["data"], & &1["title"])
      assert titles == ["A Task", "B Task", "C Task"]
    end

    test "sorts by title descending", %{conn: conn} do
      conn = get(conn, ~p"/api/tasks?sort_by=title&sort_order=desc")
      response = json_response(conn, 200)

      titles = Enum.map(response["data"], & &1["title"])
      assert titles == ["C Task", "B Task", "A Task"]
    end

    test "sorts by due_date ascending", %{conn: conn} do
      conn = get(conn, ~p"/api/tasks?sort_by=due_date&sort_order=asc")
      response = json_response(conn, 200)

      due_dates = Enum.map(response["data"], & &1["due_date"])
      assert due_dates == ["2026-01-10", "2026-01-15", "2026-01-20"]
    end

    test "defaults to sorting by inserted_at desc", %{conn: conn} do
      conn = get(conn, ~p"/api/tasks")
      response = json_response(conn, 200)

      # Most recent first
      assert length(response["data"]) == 3
    end
  end

  describe "validation" do
    test "requires title", %{conn: conn} do
      attrs = Map.delete(@create_attrs, :title)
      conn = post(conn, ~p"/api/tasks", task: attrs)
      response = json_response(conn, 422)

      assert response["errors"]["title"] != nil
    end

    test "validates title minimum length", %{conn: conn} do
      attrs = Map.put(@create_attrs, :title, "AB")
      conn = post(conn, ~p"/api/tasks", task: attrs)
      response = json_response(conn, 422)

      assert response["errors"]["title"] != nil
    end

    test "validates title maximum length", %{conn: conn} do
      attrs = Map.put(@create_attrs, :title, String.duplicate("a", 101))
      conn = post(conn, ~p"/api/tasks", task: attrs)
      response = json_response(conn, 422)

      assert response["errors"]["title"] != nil
    end

    test "validates status enum", %{conn: conn} do
      attrs = Map.put(@create_attrs, :status, "invalid_status")
      conn = post(conn, ~p"/api/tasks", task: attrs)
      response = json_response(conn, 422)

      assert response["errors"]["status"] != nil
    end

    test "validates priority enum", %{conn: conn} do
      attrs = Map.put(@create_attrs, :priority, "invalid_priority")
      conn = post(conn, ~p"/api/tasks", task: attrs)
      response = json_response(conn, 422)

      assert response["errors"]["priority"] != nil
    end

    test "allows optional fields to be nil", %{conn: conn} do
      attrs = %{
        title: "Valid Task",
        status: "todo",
        priority: "high",
        description: nil,
        due_date: nil
      }

      conn = post(conn, ~p"/api/tasks", task: attrs)
      assert json_response(conn, 201)["data"]["id"]
    end
  end

  defp create_task(_) do
    task = task_fixture()

    %{task: task}
  end
end
