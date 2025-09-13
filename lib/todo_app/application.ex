defmodule TodoApp.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      TodoAppWeb.Telemetry,
      {DNSCluster, query: Application.get_env(:todo_app, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: TodoApp.PubSub},
      {Finch, name: TodoApp.Finch},
      TodoAppWeb.Endpoint
    ]

    opts = [strategy: :one_for_one, name: TodoApp.Supervisor]
    Supervisor.start_link(children, opts)
  end

  @impl true
  def config_change(changed, _new, removed) do
    TodoAppWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end