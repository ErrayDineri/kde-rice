from dataclasses import dataclass

@dataclass
class Blade:
    name: str
    edge: float = 0.98  # sharpness

    def strike(self, target: str) -> str:
        return f"{self.name} cuts {target}!"

print(Blade("Muramasa").strike("the night"))
