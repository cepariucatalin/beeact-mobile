def is_valid_latitude(value: float) -> bool:
    return -90.0 <= value <= 90.0


def is_valid_longitude(value: float) -> bool:
    return -180.0 <= value <= 180.0
