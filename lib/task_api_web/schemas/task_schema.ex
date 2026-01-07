defmodule TaskApiWeb.Schemas.TaskSchema do
  require OpenApiSpex
  alias OpenApiSpex.Schema

  defmodule Task do
    OpenApiSpex.schema(%{
      title: "Task",
      description: "A task in the task management system",
      type: :object,
      properties: %{
        id: %Schema{type: :integer, description: "Task ID"},
        title: %Schema{type: :string, description: "Task title", minLength: 3, maxLength: 100},
        description: %Schema{type: :string, description: "Task description", nullable: true},
        status: %Schema{
          type: :string,
          description: "Task status",
          enum: ["todo", "in_progress", "done"]
        },
        priority: %Schema{
          type: :string,
          description: "Task priority",
          enum: ["low", "medium", "high"]
        },
        due_date: %Schema{type: :string, description: "Due date", format: :date, nullable: true},
        inserted_at: %Schema{
          type: :string,
          description: "Creation timestamp",
          format: :"date-time"
        },
        updated_at: %Schema{
          type: :string,
          description: "Last update timestamp",
          format: :"date-time"
        }
      },
      required: [:id, :title],
      example: %{
        "id" => 1,
        "title" => "Complete project documentation",
        "description" => "Write comprehensive API documentation",
        "status" => "in_progress",
        "priority" => "high",
        "due_date" => "2026-01-15",
        "inserted_at" => "2026-01-01T10:00:00Z",
        "updated_at" => "2026-01-01T10:00:00Z"
      }
    })
  end

  defmodule TaskRequest do
    OpenApiSpex.schema(%{
      title: "TaskRequest",
      description: "POST/PUT body for creating or updating a task",
      type: :object,
      properties: %{
        title: %Schema{type: :string, description: "Task title", minLength: 3, maxLength: 100},
        description: %Schema{type: :string, description: "Task description", nullable: true},
        status: %Schema{
          type: :string,
          description: "Task status",
          enum: ["todo", "in_progress", "done"]
        },
        priority: %Schema{
          type: :string,
          description: "Task priority",
          enum: ["low", "medium", "high"]
        },
        due_date: %Schema{type: :string, description: "Due date", format: :date, nullable: true}
      },
      required: [:title],
      example: %{
        "title" => "Complete project documentation",
        "description" => "Write comprehensive API documentation",
        "status" => "in_progress",
        "priority" => "high",
        "due_date" => "2026-01-15"
      }
    })
  end

  defmodule TaskResponse do
    OpenApiSpex.schema(%{
      title: "TaskResponse",
      description: "Response schema for single task",
      type: :object,
      properties: %{
        data: Task
      },
      example: %{
        "data" => %{
          "id" => 1,
          "title" => "Complete project documentation",
          "description" => "Write comprehensive API documentation",
          "status" => "in_progress",
          "priority" => "high",
          "due_date" => "2026-01-15",
          "inserted_at" => "2026-01-01T10:00:00Z",
          "updated_at" => "2026-01-01T10:00:00Z"
        }
      }
    })
  end

  defmodule TasksResponse do
    OpenApiSpex.schema(%{
      title: "TasksResponse",
      description: "Response schema for multiple tasks",
      type: :object,
      properties: %{
        data: %Schema{type: :array, items: Task}
      },
      example: %{
        "data" => [
          %{
            "id" => 1,
            "title" => "Complete project documentation",
            "description" => "Write comprehensive API documentation",
            "status" => "in_progress",
            "priority" => "high",
            "due_date" => "2026-01-15",
            "inserted_at" => "2026-01-01T10:00:00Z",
            "updated_at" => "2026-01-01T10:00:00Z"
          }
        ]
      }
    })
  end

  defmodule PaginationMetadata do
    OpenApiSpex.schema(%{
      title: "PaginationMetadata",
      description: "Pagination metadata",
      type: :object,
      properties: %{
        page: %Schema{type: :integer, description: "Current page number"},
        page_size: %Schema{type: :integer, description: "Number of items per page"},
        total: %Schema{type: :integer, description: "Total number of items"},
        total_pages: %Schema{type: :integer, description: "Total number of pages"}
      },
      required: [:page, :page_size, :total, :total_pages],
      example: %{
        "page" => 1,
        "page_size" => 10,
        "total" => 42,
        "total_pages" => 5
      }
    })
  end

  defmodule TasksPaginatedResponse do
    OpenApiSpex.schema(%{
      title: "TasksPaginatedResponse",
      description: "Response schema for paginated tasks",
      type: :object,
      properties: %{
        data: %Schema{type: :array, items: Task},
        metadata: PaginationMetadata
      },
      required: [:data, :metadata],
      example: %{
        "data" => [
          %{
            "id" => 1,
            "title" => "Complete project documentation",
            "description" => "Write comprehensive API documentation",
            "status" => "in_progress",
            "priority" => "high",
            "due_date" => "2026-01-15",
            "inserted_at" => "2026-01-01T10:00:00Z",
            "updated_at" => "2026-01-01T10:00:00Z"
          }
        ],
        "metadata" => %{
          "page" => 1,
          "page_size" => 10,
          "total" => 42,
          "total_pages" => 5
        }
      }
    })
  end
end
