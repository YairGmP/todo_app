# defmodule TodoAppWeb.TodoFormLive do
#   use TodoAppWeb, :live_view

#   @impl true
#   def mount(%{"id" => id}, _session, socket) do
#     {:ok,
#      assign(socket,
#        task: %{id: String.to_integer(id), title: "", description: "", start_date: "", due_date: ""},
#        editing: true
#      )}
#   end

#   def mount(_params, _session, socket) do
#     {:ok,
#      assign(socket,
#        task: %{title: "", description: "", start_date: "", due_date: ""},
#        editing: false
#      )}
#   end

#   @impl true
#   def handle_event("save_task", %{"task" => task_params}, socket) do
#     task_data = %{
#       title: task_params["title"],
#       description: task_params["description"],
#       start_date: task_params["start_date"],
#       due_date: task_params["due_date"],
#       done: false
#     }

#     task_data = if socket.assigns.editing do
#       Map.put(task_data, :id, socket.assigns.task.id)
#     else
#       task_data
#     end

#     Phoenix.PubSub.broadcast(
#       TodoApp.PubSub,
#       "tasks",
#       {:task_event, self(), if(socket.assigns.editing, do: :task_updated, else: :task_created), task_data}
#     )

#     {:noreply, push_navigate(socket, to: ~p"/")}
#   end

#   @impl true
#   def handle_event("validate", %{"task" => _task_params}, socket) do
#     {:noreply, socket}
#   end

#   @impl true
#   def handle_event("cancel", _params, socket) do
#     {:noreply, push_navigate(socket, to: ~p"/")}
#   end

#   def render(assigns) do
#     ~H"""
#     <div class="min-h-screen p-6 bg-gray-100 flex items-center justify-center">
#       <div class="bg-white p-6 rounded-2xl shadow-lg w-full max-w-md">
#         <h2 class="text-xl font-bold mb-4"><%= if @editing, do: "Editar", else: "Nueva" %> Tarea</h2>

#         <.form
#           for={%{}}
#           as={:task}
#           phx-submit="save_task"
#           phx-change="validate"
#           class="space-y-4"
#         >
#           <div>
#             <label class="block text-gray-700 mb-1">Title</label>
#             <input
#               type="text"
#               name="task[title]"
#               value={@task.title}
#               class="w-full border rounded px-3 py-2 mt-1"
#               required
#             />
#           </div>

#           <div>
#             <label class="block text-gray-700 mb-1">Description</label>
#             <textarea
#               name="task[description]"
#               class="w-full border rounded px-3 py-2 mt-1"
#             ><%= @task.description %></textarea>
#           </div>

#           <div>
#             <label class="block text-gray-700 mb-1">Start Date</label>
#             <input
#               type="date"
#               name="task[start_date]"
#               value={@task.start_date}
#               class="w-full border rounded px-3 py-2 mt-1"
#             />
#           </div>

#           <div>
#             <label class="block text-gray-700 mb-1">Due Date</label>
#             <input
#               type="date"
#               name="task[due_date]"
#               value={@task.due_date}
#               class="w-full border rounded px-3 py-2 mt-1"
#             />
#           </div>

#           <div class="flex justify-end space-x-2">
#             <button
#               type="button"
#               class="bg-gray-300 text-gray-700 px-4 py-2 rounded"
#               phx-click="cancel"
#             >
#               Cancelar
#             </button>
#             <button
#               type="submit"
#               class="bg-blue-500 text-white px-4 py-2 rounded"
#             >
#               <%= if @editing, do: "Actualizar", else: "Crear" %>
#             </button>
#           </div>
#         </.form>
#       </div>
#     </div>
#     """
#   end
# end