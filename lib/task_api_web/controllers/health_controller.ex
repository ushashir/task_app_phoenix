defmodule TaskApiWeb.HealthController do
  use TaskApiWeb, :controller
  use OpenApiSpex.ControllerSpecs

  alias OpenApiSpex.Schema

  tags ["health"]

  operation :index,
    summary: "Health check",
    description: "Returns the health status of the API",
    responses: [
      ok: {
        "Health status",
        "application/json",
        %Schema{
          type: :object,
          properties: %{
            status: %Schema{type: :string, example: "ok"},
            timestamp: %Schema{type: :string, format: :"date-time"}
          }
        }
      }
    ]

  def index(conn, _params) do
    json(conn, %{status: "ok", timestamp: DateTime.utc_now()})
  end
end
