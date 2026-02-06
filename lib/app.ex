defmodule Agenda.Option do
  defstruct [:key, :title, :kind]
end

defmodule Agenda.Event do
  defstruct [
    :id,
    :day,
    :title,
    :start_time,
    :end_time,
    :type,
    :reminder_at,
    :options
  ]
end

defmodule Agenda.Routine do
  alias Agenda.{Event, Option}

  def daily(day) do
    [
      %Event{id: 1, day: day, title: "Acordar e banho",
        start_time: ~T[08:00:00], end_time: ~T[08:20:00],
        type: :fixed, reminder_at: ~T[08:00:00]},

      %Event{id: 2, day: day, title: "Café da manhã",
        start_time: ~T[08:20:00], end_time: ~T[08:40:00],
        type: :fixed, reminder_at: ~T[08:20:00]},

      %Event{id: 3, day: day, title: "Estudo de programação",
        start_time: ~T[08:40:00], end_time: ~T[10:30:00],
        type: :fixed, reminder_at: ~T[08:35:00]},

      %Event{id: 4, day: day, title: "Lazer da manhã",
        start_time: ~T[10:30:00], end_time: ~T[11:30:00],
        type: :fixed, reminder_at: ~T[10:30:00]},

      %Event{id: 5, day: day, title: "Almoço",
        start_time: ~T[11:30:00], end_time: ~T[12:30:00],
        type: :fixed, reminder_at: ~T[11:30:00]},

      %Event{id: 6, day: day, title: "Tarde principal",
        start_time: ~T[12:30:00], end_time: ~T[14:30:00],
        type: :conditional, reminder_at: ~T[12:30:00],
        options: [
          %Option{key: :A, title: "Tempo com Guilherme", kind: :social},
          %Option{key: :B, title: "Afazeres no PC", kind: :work}
        ]},

      %Event{id: 7, day: day, title: "Exercício físico",
        start_time: ~T[15:30:00], end_time: ~T[16:15:00],
        type: :fixed, reminder_at: ~T[15:30:00]},

      %Event{id: 8, day: day, title: "Banho",
        start_time: ~T[16:15:00], end_time: ~T[16:35:00],
        type: :fixed, reminder_at: ~T[16:15:00]},

      %Event{id: 9, day: day, title: "Tempo com meu pai",
        start_time: ~T[16:35:00], end_time: ~T[17:30:00],
        type: :fixed, reminder_at: ~T[16:35:00]},

      %Event{id: 10, day: day, title: "Jantar",
        start_time: ~T[17:30:00], end_time: ~T[18:30:00],
        type: :fixed, reminder_at: ~T[17:30:00]},

      %Event{id: 11, day: day, title: "Lazer noturno",
        start_time: ~T[18:30:00], end_time: ~T[19:30:00],
        type: :fixed, reminder_at: ~T[18:30:00]},

      %Event{id: 12, day: day, title: "Banho, higiene pessoal e remédios",
        start_time: ~T[19:30:00], end_time: ~T[20:00:00],
        type: :fixed, reminder_at: ~T[19:30:00]},

      %Event{id: 13, day: day, title: "Dormir",
        start_time: ~T[20:00:00], end_time: ~T[08:00:00],
        type: :fixed, reminder_at: ~T[20:00:00]}
    ]
  end
end

defmodule Agenda.Checklist do
  def show(day, feitos) do
    Agenda.Routine.daily(day)
    |> Enum.each(fn event ->
      status =
        if event.id in feitos do
          "OK"
        else
          "--"
        end

      horario = "#{event.start_time} - #{event.end_time}"

      IO.puts("#{status} [#{event.id}] #{horario} | #{event.title}")

      if event.type == :conditional and event.options do
        Enum.each(event.options, fn opt ->
          IO.puts("     -> (#{opt.key}) #{opt.title}")
        end)
      end
    end)
  end
end
