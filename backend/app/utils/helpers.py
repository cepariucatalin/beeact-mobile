from collections.abc import Iterable
from typing import TypeVar


T = TypeVar("T")


def chunked(items: Iterable[T], size: int) -> list[list[T]]:
    batch: list[T] = []
    chunks: list[list[T]] = []
    for item in items:
        batch.append(item)
        if len(batch) == size:
            chunks.append(batch)
            batch = []
    if batch:
        chunks.append(batch)
    return chunks
