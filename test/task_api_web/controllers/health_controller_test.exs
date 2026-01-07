defmodule TaskApiWeb.HealthControllerTest do
  use TaskApiWeb.ConnCase

  describe "GET /api/health" do
    test "returns ok status", %{conn: conn} do
      conn = get(conn, ~p"/api/health")
      response = json_response(conn, 200)

      assert response["status"] == "ok"
      assert Map.has_key?(response, "timestamp")
    end

    test "returns current timestamp", %{conn: conn} do
      before_request = DateTime.utc_now()
      conn = get(conn, ~p"/api/health")
      after_request = DateTime.utc_now()

      response = json_response(conn, 200)
      {:ok, timestamp, _} = DateTime.from_iso8601(response["timestamp"])

      assert DateTime.compare(timestamp, before_request) in [:gt, :eq]
      assert DateTime.compare(timestamp, after_request) in [:lt, :eq]
    end
  end
end
