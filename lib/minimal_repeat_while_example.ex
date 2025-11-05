defmodule MinimalRepeatWhileExample do
  import NimbleParsec

  defmodule Helpers do
    def put_in_context(combinator \\ empty(), to_move, tag),
      do: post_traverse(combinator, to_move, {:do_put_in_context, [tag]})

    def do_put_in_context(rest, [arg], context, _line, _offset, tag),
      do: {rest, [], Map.put(context, tag, arg)}

    def do_put_in_context(_, many, _, _, _, _),
      do: {:error, "put_in_context/3 expected a single token, got: #{inspect(many)}"}
  end

  defmodule Example do
    import MinimalRepeatWhileExample.Helpers

    defmodule User do
      def parser() do
        unwrap_and_tag(ascii_string([{:not, ?|}], min: 1), :name)
        |> ignore(ascii_char([?|]))
        |> unwrap_and_tag(ascii_string([{:not, ?|}], min: 1), :email)
        |> ignore(ascii_char([?|]))
        |> unwrap_and_tag(integer(min: 1), :shoe_size)
        |> optional(ignore(ascii_char([?&])))
      end
    end

    defparsec(
      :parser,
      ignore(string("Prefix!"))
      |> put_in_context(integer(min: 1), :user_count)
      |> label("User count")
      |> ignore(ascii_char([?@]))
      |> tag(
        repeat_while(User.parser(), :while_parsing_users),
        :users
      )
      |> ignore(string(",Suffix!"))
    )

    defp while_parsing_users(x, context, y, z) do
      IO.inspect({x, context, y, z})

      case context[:user_count] do
        0 -> {:halt, context}
        n -> {:cont, %{context | user_count: n - 1}}
      end
    end
  end

  def run() do
    Example.parser(
      "Prefix!3@Test Testson|test@example.com|10&Test von Test|test@vontest.example.com|7&Test leTest|letest@example.com|11,Suffix!"
    )
  end
end
