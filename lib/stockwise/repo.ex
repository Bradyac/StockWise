defmodule Stockwise.Repo do
  use Ecto.Repo,
    otp_app: :stockwise,
    adapter: Ecto.Adapters.Postgres
end
