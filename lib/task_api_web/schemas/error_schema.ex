defmodule TaskApiWeb.Schemas.ErrorSchema do
  require OpenApiSpex
  alias OpenApiSpex.Schema

  defmodule Error do
    OpenApiSpex.schema(%{
      title: "Error",
      description: "Error response",
      type: :object,
      properties: %{
        errors: %Schema{
          type: :object,
          description: "Error details",
          additionalProperties: %Schema{
            type: :array,
            items: %Schema{type: :string}
          }
        }
      },
      example: %{
        "errors" => %{
          "title" => ["can't be blank", "should be at least 3 character(s)"]
        }
      }
    })
  end
end
