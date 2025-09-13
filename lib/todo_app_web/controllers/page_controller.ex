defmodule TodoAppWeb.PageController do
  use TodoAppWeb, :controller

  def home(conn, _params) do
    redirect(conn, to: ~p"/todos")
  end
end