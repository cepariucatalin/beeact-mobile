from app.database import Base
from app.models import WeatherCache
from app.modules.alerts.models import Alert
from app.modules.apiaries.models import Apiary
from app.modules.hives.models import Hive
from app.modules.inspections.models import Inspection
from app.modules.treatments.models import Treatment
from app.modules.users.models import User
from app.modules.varroa.models import VarroaReport


def test_all_expected_tables_are_registered() -> None:
    expected_tables = {
        "users",
        "apiaries",
        "hives",
        "inspections",
        "treatments",
        "varroa_reports",
        "alerts",
        "weather_cache",
    }

    assert expected_tables.issubset(set(Base.metadata.tables))


def test_model_symbols_are_importable() -> None:
    assert all([User, Apiary, Hive, Inspection, Treatment, VarroaReport, Alert, WeatherCache])
