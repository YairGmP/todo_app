defmodule TodoApp.Todo do
  defstruct [:id, :title, :completed]

  def new(attrs \\ %{}) do
    %__MODULE__{
      id: System.unique_integer([:positive]),
      title: Map.get(attrs, :title, ""),
      completed: Map.get(attrs, :completed, false)
    }
  end

  def toggle(todo) do
    %{todo | completed: !todo.completed}
  end

  def update(todo, attrs) do
    %{todo | title: Map.get(attrs, :title, todo.title)}
  end
end
