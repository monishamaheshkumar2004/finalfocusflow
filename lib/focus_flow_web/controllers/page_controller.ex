defmodule FocusFlowWeb.PageController do
  use FocusFlowWeb, :controller

  def home(conn, _params) do
    if conn.assigns[:current_user] do
      redirect(conn, to: "/tasks")
    else
      render(conn, :home)
    end
  end
end
