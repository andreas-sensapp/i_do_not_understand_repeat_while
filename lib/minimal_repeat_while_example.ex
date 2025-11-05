defmodule Helpers do
  import NimbleParsec

  def put_in_context(combinator \\ empty(), to_move, tag),
    do: post_traverse(combinator, to_move, {:do_put_in_context, [tag]})

  def do_put_in_context(rest, [arg], context, _line, _offset, tag),
    do: {rest, [], Map.put(context, tag, arg)}

  def do_put_in_context(_, many, _, _, _, _),
    do: {:error, "put_in_context/3 expected a single token, got: #{inspect(many)}"}
end

defmodule User do
  import NimbleParsec

  def user_parser() do
    unwrap_and_tag(ascii_string([{:not, ?|}], min: 1), :name)
    |> ignore(ascii_char([?|]))
    |> unwrap_and_tag(ascii_string([{:not, ?|}], min: 1), :email)
    |> ignore(ascii_char([?|]))
    |> unwrap_and_tag(integer(min: 1), :shoe_size)
    |> optional(ignore(ascii_char([?&])))
  end
end

defmodule MinimalRepeatWhileExample do
  import NimbleParsec
  import Helpers
  import User

  defparsec(
    :parser,
    ignore(string("Prefix!"))
    |> put_in_context(integer(min: 1), :user_count)
    |> label("User count")
    |> ignore(ascii_char([?@]))
    |> tag(
      repeat_while(user_parser(), :while_parsing_users),
      :users
    )
    |> ignore(string(",Suffix!"))
  )

  defp while_parsing_users(rest, context, args, pos) do
    IO.inspect({rest, context, args, pos})

    case context[:user_count] do
      0 -> {:halt, context}
      n -> {:cont, %{context | user_count: n - 1}}
    end
  end

  def run() do
    parser(
      "Prefix!3@Test Testson|test@example.com|10&Test von Test|test@vontest.example.com|7&Test leTest|letest@example.com|11,Suffix!"
    )
  end
end
