defmodule CardDimensionWeb.PlayerLive.Login do
  use CardDimensionWeb, :live_view

  alias CardDimension.Accounts

  @impl true
  def render(assigns) do
    ~H"""
    <style>
      .container {
        background: rgba(255, 255, 255, 0.3);
        margin: auto;
        max-width: 400px;
        padding: 30px;
        box-shadow: 2px 2px 10px rgba(0, 0, 0, 0.3);
        border-radius: 8px;
      }

      .title {
        size: 1.5em;
        text-align: center;
      }
    </style>
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div class="container">
        <div>
          <header>
            <h1 class="title">Log in</h1>
            <div :if={@current_scope}>
              Você precisa reautenticar para realizar essa ação.
            </div>
          </header>
        </div>

        <div>
          <p>Entrar com Login e Senha</p>
          <.form
            :let={f}
            for={@form}
            id="login_form_password"
            action={~p"/players/log-in"}
            phx-submit="submit_password"
            phx-trigger-action={@trigger_submit}
          >
            <.input
              readonly={!!@current_scope}
              field={f[:nickname]}
              type="text"
              label="Nickname"
              autocomplete="nickname"
              spellcheck="false"
              style="margin-bottom: 5px"
              required
            />
            <.input
              field={@form[:password]}
              type="password"
              label="Password"
              autocomplete="current-password"
              spellcheck="false"
            />
            <br />
            <.button class="btn btn-primary w-full" name={@form[:remember_me].name} value="true">
              Entrar e manter logado <span aria-hidden="true">→</span>
            </.button>
            <.button class="btn btn-primary btn-soft w-full mt-2">
              Entrar só agorinha
            </.button>
          </.form>
        </div>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    nickname =
      Phoenix.Flash.get(socket.assigns.flash, :nickname) ||
        get_in(socket.assigns, [:current_scope, Access.key(:player), Access.key(:nickname)])

    form = to_form(%{"nickname" => nickname}, as: "player")

    {:ok, assign(socket, form: form, trigger_submit: false)}
  end

  @impl true
  def handle_event("submit_password", _params, socket) do
    {:noreply, assign(socket, :trigger_submit, true)}
  end

  # defp local_mail_adapter? do
  #   Application.get_env(:card_dimension, CardDimension.Mailer)[:adapter] == Swoosh.Adapters.Local
  # end
end
