defmodule FocusFlowWeb.Plugs.RequireAuth do
  import Plug.Conn

  def init(opts), do: opts

  def call(conn, _opts) do
    AshAuthentication.Phoenix.Plug.require_authenticated(conn, [])
  end
end

