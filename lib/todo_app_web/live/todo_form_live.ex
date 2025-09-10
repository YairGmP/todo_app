defmodule TodoAppWeb.TodoFormLive do
  use TodoAppWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, form_data: %{title: ""}, message: "Formulario funcionando")}
  end

  @impl true
  def handle_event("save", _params, socket) do
    {:noreply, socket}
  end

  @impl true
  def handle_event("validate", _params, socket) do
    {:noreply, socket}
  end

  @impl true
  def handle_event("clear_form", _params, socket) do
    {:noreply, socket}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="p-6">
      <h1 class="text-2xl font-bold mb-4">Formulario de Todo</h1>
      <p>{@message}</p>

      <div class="my-4">
        <.link navigate={~p"/"} class="text-blue-600 underline">
          ← Volver a la lista
        </.link>
      </div>
    </div>
    """
  end
end
