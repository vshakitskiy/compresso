-module(compresso_ffi).

-export([brotli_deflate/1, brotli_inflate/1]).

brotli_deflate(Data) ->
  case brotli:encode(Data) of
    {ok, EncodedData} -> {ok, EncodedData};
    error -> {error, nil}
  end.

brotli_inflate(Data) ->
  case brotli:decode(Data) of
    {ok, DecodedData} -> {ok, DecodedData};
    error -> {error, nil}
  end.