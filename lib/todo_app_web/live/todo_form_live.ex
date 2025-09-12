defmodule TodoAppWeb.TodoFormLive do
  use Phoenix.LiveView

  def mount(_params, _session, socket) do
    {:ok,
     assign(socket,
       tasks: [],
       show_modal: false,
       editing_task_id: nil,
       search: ""
     )}
  end

  # Crear nueva tarea
  def handle_event(
        "new_task",
        %{
          "title" => title,
          "description" => description,
          "start_date" => start_date,
          "due_date" => due_date
        },
        socket
      ) do
    new_task = %{
      id: Enum.count(socket.assigns.tasks) + 1,
      title: title,
      description: description,
      start_date: start_date,
      due_date: due_date,
      done: false
    }

    {:noreply,
     assign(socket,
       tasks: socket.assigns.tasks ++ [new_task],
       show_modal: false
     )}
  end

  # Editar tarea
  def handle_event("edit_task", %{"id" => id}, socket) do
    {:noreply, assign(socket, editing_task_id: String.to_integer(id))}
  end

  # Guardar cambios
  def handle_event("save_task", params, socket) do
    id = String.to_integer(params["id"])

    tasks =
      Enum.map(socket.assigns.tasks, fn task ->
        if task.id == id do
          %{
            task
            | title: Map.get(params, "title", task.title),
              description: Map.get(params, "description", task.description),
              start_date: Map.get(params, "start_date", task.start_date),
              due_date: Map.get(params, "due_date", task.due_date)
          }
        else
          task
        end
      end)

    {:noreply, assign(socket, tasks: tasks, editing_task_id: nil)}
  end

  # Eliminar tarea
  def handle_event("delete_task", %{"id" => id}, socket) do
    tasks = Enum.reject(socket.assigns.tasks, fn task -> task.id == String.to_integer(id) end)
    {:noreply, assign(socket, tasks: tasks)}
  end

  # Marcar tarea como hecha
  def handle_event("toggle_done", %{"id" => id}, socket) do
    tasks =
      Enum.map(socket.assigns.tasks, fn task ->
        if task.id == String.to_integer(id), do: %{task | done: !task.done}, else: task
      end)

    {:noreply, assign(socket, tasks: tasks)}
  end

  # Abrir / cerrar modal
  def handle_event("show_modal", _params, socket),
    do: {:noreply, assign(socket, show_modal: true)}

  def handle_event("close_modal", _params, socket),
    do: {:noreply, assign(socket, show_modal: false)}

  # Buscar tareas
  def handle_event("search", %{"search" => value}, socket) do
    {:noreply, assign(socket, search: value)}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen p-6 bg-gray-100">
      <!-- Header -->
      <div class="flex flex-col md:flex-row md:justify-between md:items-center mb-6 space-y-4 md:space-y-0">
        <h1 class="text-4xl font-bold">To Do</h1>
        <div class="flex items-center space-x-4">
          <!-- Search -->
          <form phx-change="search" class="relative">
            <input
              type="text"
              name="search"
              value={@search}
              placeholder="Search by title..."
              class="border rounded-full px-4 py-2 pl-10 shadow w-full md:w-auto"
            />
            <span class="absolute left-3 top-2.5 text-gray-400">🔍</span>
          </form>
          <!-- Add -->
          <button
            class="bg-blue-500 text-white px-4 py-2 rounded-lg shadow hover:bg-blue-600 transition"
            phx-click="show_modal"
          >
            + Add Task
          </button>
        </div>
      </div>

      <!-- TABLE (solo escritorio y tablets grandes) -->
      <div class="overflow-hidden rounded-2xl shadow hidden md:block">
        <div class="grid grid-cols-7 bg-blue-400 text-white font-semibold px-6 py-3 text-center">
          <p>#</p>
          <p>Title</p>
          <p>Description</p>
          <p>Start Date</p>
          <p>Due Date</p>
          <p>Done</p>
          <p>Actions</p>
        </div>

        <%= for task <- Enum.filter(@tasks, fn t ->
          String.contains?(String.downcase(t.title), String.downcase(@search))
        end) do %>
          <div class="grid grid-cols-7 bg-white px-6 py-4 border-b items-center text-center">
            <p>{task.id}</p>

            <%= if @editing_task_id == task.id do %>
              <!-- Inputs en modo edición -->
              <form phx-submit="save_task" class="contents">
                <input type="hidden" name="id" value={task.id} />
                <input type="text" name="title" value={task.title} class="border rounded px-2 py-1 mr-2" />
                <input type="text" name="description" value={task.description} class="border rounded px-2 py-1 mr-2" />
                <input type="date" name="start_date" value={task.start_date} class="border rounded px-2 py-1 mr-2" />
                <input type="date" name="due_date" value={task.due_date} class="border rounded px-2 py-1" />
                <div class="flex items-center justify-center">
                  <input type="checkbox" phx-click="toggle_done" phx-value-id={task.id} checked={task.done} />
                </div>
                <div class="flex items-center justify-center">
                  <button type="submit">💾</button>
                </div>
              </form>
            <% else %>
              <p>{task.title}</p>
              <p>{task.description}</p>
              <p>{task.start_date}</p>
              <p>{task.due_date}</p>
              <div class="flex items-center justify-center">
                <input type="checkbox" phx-click="toggle_done" phx-value-id={task.id} checked={task.done} />
              </div>
              <div class="flex items-center justify-center space-x-3">
                <button class="text-blue-500 hover:text-blue-700" phx-click="edit_task" phx-value-id={task.id}>✏️</button>
                <button class="text-red-500 hover:text-red-700" phx-click="delete_task" phx-value-id={task.id}>🗑️</button>
              </div>
            <% end %>
          </div>
        <% end %>
      </div>

      <!-- CARDS (solo mobile) -->
     <div class="space-y-4 md:hidden">
        <%= for task <- Enum.filter(@tasks, fn t ->
          String.contains?(String.downcase(t.title), String.downcase(@search))
        end) do %>
          <div class="bg-white shadow rounded-2xl p-4">
            <!-- Encabezado con ID y botones -->
            <div class="flex justify-between items-start">
              <p class="text-sm text-gray-500"># <%= task.id %></p>
              <div class="flex space-x-2">
                <button class="text-blue-500 hover:text-blue-700" phx-click="edit_task" phx-value-id={task.id}>✏️</button>
                <button class="text-red-500 hover:text-red-700" phx-click="delete_task" phx-value-id={task.id}>🗑️</button>
              </div>
            </div>

            <!-- Campos en línea con separación -->
            <div class="space-y-2 mt-3">
              <div class="flex items-center justify-between">
                <span class="text-sm text-gray-500 font-medium w-28">Title</span>
                <span class="text-sm text-black font-semibold flex-1 ml-4"><%= task.title %></span>
              </div>

              <div class="flex items-center justify-between">
                <span class="text-sm text-gray-500 font-medium w-28">Description</span>
                <span class="text-sm text-black font-semibold flex-1 ml-4"><%= task.description %></span>
              </div>

              <div class="flex items-center justify-between">
                <span class="text-sm text-gray-500 font-medium w-28">Start Date</span>
                <span class="text-sm text-black font-semibold flex-1 ml-4"><%= task.start_date %></span>
              </div>

              <div class="flex items-center justify-between">
                <span class="text-sm text-gray-500 font-medium w-28">Due Date</span>
                <span class="text-sm text-black font-semibold flex-1 ml-4"><%= task.due_date %></span>
              </div>

              <div class="flex items-center justify-between">
                <span class="text-sm text-gray-500 font-medium w-28">Done</span>
                <span class="flex-1 ml-4">
                  <input
                    type="checkbox"
                    class="form-checkbox h-4 w-4 text-black border-gray-400 rounded"
                    phx-click="toggle_done"
                    phx-value-id={task.id}
                    checked={task.done}
                  />
                </span>
              </div>
            </div>
          </div>
        <% end %>
      </div>

      <!-- Modal -->
      <%= if @show_modal do %>
        <div class="fixed inset-0 w-screen h-screen bg-gray-500 bg-opacity-75 flex items-center justify-center">
          <div class="bg-white p-6 rounded-2xl shadow-lg w-96">
            <h2 class="text-xl font-bold mb-4">New Task</h2>
            <form phx-submit="new_task">
              <div class="mb-4">
                <label class="block text-gray-700">Title</label>
                <input type="text" name="title" class="w-full border rounded px-3 py-2 mt-1" required />
              </div>
              <div class="mb-4">
                <label class="block text-gray-700">Description</label>
                <textarea name="description" class="w-full border rounded px-3 py-2 mt-1" required></textarea>
              </div>
              <div class="mb-4">
                <label class="block text-gray-700">Start Date</label>
                <input type="date" name="start_date" class="w-full border rounded px-3 py-2 mt-1" required/>
              </div>
              <div class="mb-4">
                <label class="block text-gray-700">Due Date</label>
                <input type="date" name="due_date" class="w-full border rounded px-3 py-2 mt-1" required min={Date.utc_today()}/>
              </div>
              <div class="flex justify-end">
                <button type="button" class="bg-gray-300 text-gray-700 px-4 py-2 rounded mr-2" phx-click="close_modal">Cancel</button>
                <button type="submit" class="bg-blue-500 text-white px-4 py-2 rounded">Save</button>
              </div>
            </form>
          </div>
        </div>
      <% end %>
    </div>
    """
  end
end
