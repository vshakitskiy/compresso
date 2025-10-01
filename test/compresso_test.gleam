import compresso
import gleam/bit_array
import gleam/list
import gleam/result
import gleam/yielder
import gleeunit

const quote = "But I must explain to you how all this mistaken idea of denouncing pleasure and praising pain was born and I will give you a complete account of the system, and expound the actual teachings of the great explorer of the truth, the master-builder of human happiness. No one rejects, dislikes, or avoids pleasure itself, because it is pleasure, but because those who do not know how to pursue pleasure rationally encounter consequences that are extremely painful. Nor again is there anyone who loves or pursues or desires to obtain pain of itself, because it is pain, but because occasionally circumstances occur in which toil and pain can procure him some great pleasure. To take a trivial example, which of us ever undertakes laborious physical exercise, except to obtain some advantage from it? But who has any right to find fault with a man who chooses to enjoy a pleasure that has no annoying consequences, or one who avoids a pain that produces no resultant pleasure?"

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn gzip_test() {
  let assert Ok(compressed) =
    compresso.gzip_deflate(bit_array.from_string(quote))
  let assert Ok(data) =
    compresso.gzip_inflate(compressed) |> result.try(bit_array.to_string)
  assert data == quote
}

pub fn gzip_yielder_test() {
  let chunks =
    chunk_text(bit_array.from_string(quote), 8, [])
    |> yielder.from_list()

  let compressed = compresso.gzip_deflate_yielder(chunks)

  let assert Ok(data) =
    yielder.fold(compressed, <<>>, fn(acc, data) { <<acc:bits, data:bits>> })
    |> compresso.gzip_inflate()
    |> result.try(bit_array.to_string)

  assert data == quote
}

pub fn brotli_test() {
  let assert Ok(compressed) =
    compresso.brotli_deflate(bit_array.from_string(quote))

  let assert Ok(data) =
    compresso.brotli_inflate(compressed) |> result.try(bit_array.to_string)
  assert data == quote
}

fn chunk_text(
  text: BitArray,
  chunk_size: Int,
  acc: List(BitArray),
) -> List(BitArray) {
  case text {
    <<chunk:bytes-size(chunk_size), rest:bits>> ->
      chunk_text(rest, chunk_size, [chunk, ..acc])
    _ -> list.reverse([text, ..acc])
  }
}
