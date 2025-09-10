defmodule TodoAppWeb.TodoLive do
  use TodoAppWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, todos: [], message: "Todo LiveView funcionando")}
  end

  @impl true
  def handle_event("add_todo", _params, socket) do
    {:noreply, socket}
  end

  @impl true
  def handle_event("toggle_todo", _params, socket) do
    {:noreply, socket}
  end

  @impl true
  def handle_event("delete_todo", _params, socket) do
    {:noreply, socket}
  end

  @impl true
  def handle_event("search", _params, socket) do
    {:noreply, socket}
  end
end
