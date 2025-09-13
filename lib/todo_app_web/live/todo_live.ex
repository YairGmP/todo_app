defmodule TodoAppWeb.TodoLive do
  use TodoAppWeb, :live_view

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

  # Eliminar tarea - CORREGIDO: Ahora reasigna IDs secuenciales
  def handle_event("delete_task", %{"id" => id}, socket) do
    tasks = Enum.reject(socket.assigns.tasks, fn task -> task.id == String.to_integer(id) end)
    # Reasignar IDs secuencialmente
    tasks_with_new_ids = 
      tasks
      |> Enum.with_index(1)
      |> Enum.map(fn {task, new_id} -> %{task | id: new_id} end)
    
    {:noreply, assign(socket, tasks: tasks_with_new_ids)}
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
      <div class="flex justify-between items-center mb-6">
        <h1 class="text-4xl font-bold">To Do</h1>
        <div class="flex items-center space-x-4">
          <!-- Search -->
          <form phx-change="search" class="relative">
            <input
              type="text"
              name="search"
              value={@search}
              placeholder="Search by title..."
              class="border rounded-full px-4 py-2 pl-10 shadow w-64"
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

    <!-- Task Table - Tabla más amplia -->
      <div class="overflow-hidden rounded-2xl shadow">
        <!-- Header row -->
        <div class="grid grid-cols-8 bg-blue-400 text-white font-semibold px-6 py-3 text-center">
          <p class="w-16">#</p>
          <p class="min-w-32">Title</p>
          <p class="min-w-48">Description</p>
          <p class="min-w-32">Start Date</p>
          <p class="min-w-32">Due Date</p>
          <p class="w-20">Done</p>
          <p class="w-32">Actions</p>
        </div>

    <!-- Rows -->
        <%= for task <- Enum.filter(@tasks, fn t ->
          String.contains?(String.downcase(t.title), String.downcase(@search))
        end) do %>
          <div class="grid grid-cols-8 bg-white px-6 py-4 border-b items-center text-center">
            <p class="w-16 font-medium"><%= task.id %></p>

            <%= if @editing_task_id == task.id do %>
              <!-- Inputs en modo edición -->
              <form phx-submit="save_task" class="contents">
                <input type="hidden" name="id" value={task.id} />

                <div class="min-w-32">
                  <input
                    type="text"
                    name="title"
                    value={task.title}
                    class="border rounded px-2 py-1 w-full"
                  />
                </div>
                <div class="min-w-48">
                  <input
                    type="text"
                    name="description"
                    value={task.description}
                    class="border rounded px-2 py-1 w-full"
                  />
                </div>
                <div class="min-w-32">
                  <input
                    type="date"
                    name="start_date"
                    value={task.start_date}
                    class="border rounded px-2 py-1 w-full"
                  />
                </div>
                <div class="min-w-32">
                  <input
                    type="date"
                    name="due_date"
                    value={task.due_date}
                    class="border rounded px-2 py-1 w-full"
                  />
                </div>

    <!-- Done -->
                <div class="flex items-center justify-center w-20">
                  <input
                    type="checkbox"
                    phx-click="toggle_done"
                    phx-value-id={task.id}
                    checked={task.done}
                    class="w-5 h-5"
                  />
                </div>

    <!-- Botón Guardar -->
                <div class="flex items-center justify-center w-32 space-x-2">
                  <button type="submit" class="bg-green-500 text-white px-3 py-1 rounded hover:bg-green-600">
                    💾
                  </button>
                  <button 
                    type="button" 
                    class="bg-gray-300 text-gray-700 px-3 py-1 rounded hover:bg-gray-400"
                    phx-click="edit_task"
                    phx-value-id={task.id}
                  >
                    ↩️
                  </button>
                </div>
              </form>
            <% else %>
              <!-- Vista normal -->
              <p class="min-w-32 font-medium truncate" title={task.title}><%= task.title %></p>
              <p class="min-w-48 truncate" title={task.description}><%= task.description %></p>
              <p class="min-w-32 text-gray-600"><%= task.start_date %></p>
              <p class="min-w-32 text-gray-600"><%= task.due_date %></p>

              <div class="flex items-center justify-center w-20">
                <input
                  type="checkbox"
                  phx-click="toggle_done"
                  phx-value-id={task.id}
                  checked={task.done}
                  class="w-5 h-5 cursor-pointer"
                />
              </div>

    <!-- Botones Editar / Eliminar -->
              <div class="flex items-center justify-center w-32 space-x-3">
                <button
                  class="text-blue-500 hover:text-blue-700 text-lg"
                  phx-click="edit_task"
                  phx-value-id={task.id}
                  title="Edit"
                >
                  ✏️
                </button>
                <button
                  class="text-red-500 hover:text-red-700 text-lg"
                  phx-click="delete_task"
                  phx-value-id={task.id}
                  title="Delete"
                >
                  🗑️
                </button>
              </div>
            <% end %>
          </div>
        <% end %>
      </div>

      <div :if={Enum.empty?(@tasks)} class="text-center py-8 text-gray-500">
        No hay tareas disponibles. Crea una nueva tarea para comenzar.
      </div>

    <!-- Modal -->
      <%= if @show_modal do %>
        <div class="fixed inset-0 w-screen h-screen bg-gray-500 bg-opacity-75 flex items-center justify-center z-50">
          <div class="bg-white p-6 rounded-2xl shadow-lg w-96">
            <h2 class="text-xl font-bold mb-4">Nueva Tarea</h2>
            <form phx-submit="new_task">
              <div class="mb-4">
                <label class="block text-gray-700 mb-1">Title</label>
                <input 
                  type="text" 
                  name="title" 
                  class="w-full border rounded px-3 py-2 mt-1" 
                  required 
                />
              </div>
              <div class="mb-4">
                <label class="block text-gray-700 mb-1">Description</label>
                <textarea 
                  name="description" 
                  class="w-full border rounded px-3 py-2 mt-1 h-20"
                ></textarea>
              </div>
              <div class="mb-4">
                <label class="block text-gray-700 mb-1">Start Date</label>
                <input 
                  type="date" 
                  name="start_date" 
                  class="w-full border rounded px-3 py-2 mt-1" 
                />
              </div>
              <div class="mb-4">
                <label class="block text-gray-700 mb-1">Due Date</label>
                <input 
                  type="date" 
                  name="due_date" 
                  class="w-full border rounded px-3 py-2 mt-1" 
                />
              </div>
              <div class="flex justify-end">
                <button
                  type="button"
                  class="bg-gray-300 text-gray-700 px-4 py-2 rounded mr-2 hover:bg-gray-400"
                  phx-click="close_modal"
                >
                  Cancelar
                </button>
                <button 
                  type="submit" 
                  class="bg-blue-500 text-white px-4 py-2 rounded hover:bg-blue-600"
                >
                  Guardar
                </button>
              </div>
            </form>
          </div>
        </div>
      <% end %>
    </div>
    """
  end
end