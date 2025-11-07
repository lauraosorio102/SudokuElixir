defmodule SudokuSolver do
  @moduledoc """
  Resolución de Sudoku mediante el método de retroceso (Backtracking)
  """

  # Punto de entrada principal
  def start do
    sudoku = [
      [5, 3, 0, 0, 7, 0, 0, 0, 0],
      [6, 0, 0, 1, 9, 5, 0, 0, 0],
      [0, 9, 8, 0, 0, 0, 0, 6, 0],
      [8, 0, 0, 0, 6, 0, 0, 0, 3],
      [4, 0, 0, 8, 0, 3, 0, 0, 1],
      [7, 0, 0, 0, 2, 0, 0, 0, 6],
      [0, 6, 0, 0, 0, 0, 2, 8, 0],
      [0, 0, 0, 4, 1, 9, 0, 0, 5],
      [0, 0, 0, 0, 8, 0, 0, 0, 9]
    ]

    IO.puts("\n TABLERO ORIGINAL:")
    display(sudoku)

    case resolve(sudoku) do
      {:solved, complete} ->
        IO.puts("SOLUCIÓN ENCONTRADA:")
        display(complete)

      :impossible ->
        IO.puts("No se encontró ninguna solución válida.")
    end
  end

  # ===============================
  # PROCESO PRINCIPAL
  # ===============================

  def resolve(board) do
    case next_empty(board) do
      nil -> {:solved, board}
      {r, c} -> test_number(board, r, c, 1)
    end
  end

  # Intentar colocar números del 1 al 9
  defp test_number(_board, _r, _c, n) when n > 9, do: :impossible

  defp test_number(board, r, c, n) do
    if can_place?(board, r, c, n) do
      updated = insert_value(board, r, c, n)

      case resolve(updated) do
        {:solved, b} -> {:solved, b}
        :impossible -> test_number(board, r, c, n + 1)
      end
    else
      test_number(board, r, c, n + 1)
    end
  end

  # ===============================
  # UTILIDADES DE VALIDACIÓN
  # ===============================

  defp can_place?(board, r, c, n) do
    not row_has?(board, r, n) and
      not col_has?(board, c, n) and
      not box_has?(board, r, c, n)
  end

  defp row_has?(board, row, value) do
    row_values = Enum.at(board, row)
    value in row_values
  end

  defp col_has?(board, col, value) do
    column = Enum.map(board, &Enum.at(&1, col))
    value in column
  end

  defp box_has?(board, row, col, value) do
    box_row = div(row, 3) * 3
    box_col = div(col, 3) * 3

    cells =
      for r <- box_row..(box_row + 2),
          c <- box_col..(box_col + 2),
          do: board |> Enum.at(r) |> Enum.at(c)

    value in cells
  end

  # ===============================
  # BÚSQUEDA Y MODIFICACIÓN DEL TABLERO
  # ===============================

  defp next_empty(board) do
    Enum.reduce_while(0..8, nil, fn row, _acc ->
      case Enum.find_index(Enum.at(board, row), &(&1 == 0)) do
        nil -> {:cont, nil}
        col -> {:halt, {row, col}}
      end
    end)
  end

  defp insert_value(board, row, col, val) do
    List.update_at(board, row, fn r_data ->
      List.replace_at(r_data, col, val)
    end)
  end

  # ===============================
  # MOSTRAR TABLERO
  # ===============================

  defp display(board) do
    IO.puts("╔═══════╤═══════╤═══════╗")

    Enum.with_index(board)
    |> Enum.each(fn {row, idx} ->
      formatted =
        row
        |> Enum.chunk_every(3)
        |> Enum.map(fn chunk ->
          Enum.map(chunk, fn x ->
            if x == 0, do: "·", else: Integer.to_string(x)
          end)
          |> Enum.join(" ")
        end)
        |> Enum.join(" │ ")

      IO.puts("║ #{formatted} ║")

      cond do
        idx in [2, 5] -> IO.puts("╟───────┼───────┼───────╢")
        idx == 8 -> IO.puts("╚═══════╧═══════╧═══════╝")
        true -> :ok
      end
    end)

    IO.puts("")
  end
end

# Ejecutar el programa
SudokuSolver.start()
