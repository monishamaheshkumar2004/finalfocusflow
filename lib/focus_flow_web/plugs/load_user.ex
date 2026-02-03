defmodule FocusFlowWeb.Plugs.LoadUser do
  import Plug.Conn

  def init(opts), do: opts

  def call(conn, _opts) do
    AshAuthentication.Phoenix.Plug.load_from_session(conn, [])
  end
end
