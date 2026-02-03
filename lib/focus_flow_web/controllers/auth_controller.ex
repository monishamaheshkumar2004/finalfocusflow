defmodule FocusFlowWeb.AuthController do
  use FocusFlowWeb, :controller
  use AshAuthentication.Phoenix.Controller

  def success(conn, _activity, user, _token) do
    IO.inspect(user, label: "AUTH_SUCCESS_USER")
    conn
    |> put_flash(:info, "Welcome back!")
    |> store_in_session(user)
    |> redirect(to: "/tasks")
  end

  def failure(conn, _activity, reason) do
    IO.inspect(reason, label: "AUTH_FAILURE_REASON")
    conn
    |> put_flash(:error, "Authentication failed.")
    |> redirect(to: "/sign-in")
  end

  def sign_out(conn, _params) do
    conn
    |> clear_session(:focus_flow)
    |> redirect(to: "/sign-in")
  end
end
