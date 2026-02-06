defmodule Rotina do
  @webhook_url "https://discord.com/api/webhooks/1469153836861100132/bBN14XADCaZTo2-IRBaQNeApa2czgvy2gKieWH9NMfc4w7Hd5zAfNaR43VUf11KDxJhr"

  def run do
    Application.ensure_all_started(:inets)
    Application.ensure_all_started(:ssl)

    mostrar_titulo()
    linhas = ler_linhas()
    lembrar_proxima_tarefa(linhas)
    loop()
  end

  defp mostrar_titulo do
    IO.puts("LISTA DE ROTINA SEMANAL")
    IO.puts("------------------------")
  end

  defp ler_linhas do
    File.read!("tarefas.txt")
    |> String.split("\n", trim: true)
  end

  defp salvar_linhas(linhas) do
    File.write!("tarefas.txt", Enum.join(linhas, "\n"))
  end

  defp mostrar_lista(linhas) do
    Enum.with_index(linhas, 1)
    |> Enum.each(fn {linha, index} ->
      [hora, tarefa, status] = String.split(linha, " | ")
      status_visual = if status == "ok", do: "OK", else: "PENDENTE"
      IO.puts("#{index}. #{hora} - #{tarefa} [#{status_visual}]")
    end)
  end

  defp notificar_discord(mensagem) do
    body = "{\"content\":\"#{mensagem}\"}"

    :httpc.request(
      :post,
      {
        String.to_charlist(@webhook_url),
        [{~c"Content-Type", ~c"application/json"}],
        ~c"application/json",
        body
      },
      [],
      []
    )
  end

  defp lembrar_proxima_tarefa(linhas) do
    agora =
      Time.utc_now()
      |> Time.add(-3 * 3600)
      |> Time.to_string()
      |> String.slice(0, 5)

    proxima =
      linhas
      |> Enum.map(fn linha ->
        [hora, tarefa, status] = String.split(linha, " | ")
        {hora, tarefa, status}
      end)
      |> Enum.filter(fn {hora, _tarefa, status} ->
        status != "ok" and hora >= agora
      end)
      |> Enum.sort_by(fn {hora, _, _} -> hora end)
      |> List.first()

    if proxima do
      {hora, tarefa, _} = proxima
      notificar_discord("⏰ Lembrete: #{hora} - #{tarefa}")
    end
  end

  defp alternar(linhas, numero) do
    Enum.with_index(linhas, 1)
    |> Enum.map(fn {linha, index} ->
      if index == numero do
        [hora, tarefa, status] = String.split(linha, " | ")
        novo = if status == "ok", do: "pendente", else: "ok"
        "#{hora} | #{tarefa} | #{novo}"
      else
        linha
      end
    end)
  end

  defp loop do
    linhas = ler_linhas()
    mostrar_lista(linhas)

    entrada =
      IO.gets("\nDigite o numero da tarefa (Enter para sair): ")
      |> to_string()
      |> String.trim()

    if entrada == "" do
      IO.puts("\nEncerrado.")
    else
      numero = String.to_integer(entrada)

      linhas
      |> alternar(numero)
      |> salvar_linhas()

      IO.puts("\nAtualizado!\n")
      loop()
    end
  end
end

Rotina.run()
