defmodule Planeswalkerkit.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      PlaneswalkerkitWeb.Telemetry,
      {DNSCluster, query: Application.get_env(:planeswalkerkit, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Planeswalkerkit.PubSub},
      # Start a worker by calling: Planeswalkerkit.Worker.start_link(arg)
      # {Planeswalkerkit.Worker, arg},
      # Start to serve requests, typically the last entry
      PlaneswalkerkitWeb.Endpoint
    ]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Planeswalkerkit.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    PlaneswalkerkitWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
