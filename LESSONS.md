# Lessons Learned

- Rojek diagnostic v2 placed verbose object inventories before module-source extraction, exhausting the 95 KB report limit; prioritize targeted ModuleScript source and keep inventories compact.
- Rojek vehicle diagnosis must resolve the live vehicle from `Humanoid.SeatPart` and its Model ancestor; a guessed `RojekRuntime.Vehicles.Motor_<UserId>` path can miss the actual seated motor.
