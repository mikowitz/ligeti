defmodule Ligeti.MixProject do
  use Mix.Project

  def project do
    [
      app: :ligeti,
      version: "0.1.0",
      elixir: "~> 1.20",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  def cli do
    [
      preferred_envs: [
        "test.interactive": :test
      ]
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:covenant, "~> 0.2", only: [:dev, :test], runtime: false},
      {:mix_test_interactive, "~> 6.0", only: [:test], runtime: false},
      {:stream_data, "~> 1.4", only: [:dev, :test]}
    ]
  end
end
