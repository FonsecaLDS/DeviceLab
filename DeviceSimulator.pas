unit DeviceSimulator;

{$mode objfpc}{$H+}

interface

uses
  SysUtils;

type
  TDeviceValues = record
    Temperature: Double;
    RPM: Integer;
    Voltage: Double;
    Current: Double;
    SignalQuality: Integer;
    ErrorCount: Integer;
    LastPacketTime: TDateTime;
  end;

  TDeviceSimulator = class
  private
    FValues: TDeviceValues;
    FIsRunning: Boolean;
    function RandomRangeFloat(const AMin, AMax: Double): Double;
  public
    constructor Create;
    procedure Reset;
    procedure Start;
    procedure Stop;
    procedure GenerateNextValues;
    property IsRunning: Boolean read FIsRunning;
    property Values: TDeviceValues read FValues;
  end;

implementation

constructor TDeviceSimulator.Create;
begin
  inherited Create;
  Randomize;
  Reset;
end;

procedure TDeviceSimulator.Reset;
begin
  FValues.Temperature := 35.0;
  FValues.RPM := 600;
  FValues.Voltage := 12.4;
  FValues.Current := 0.5;
  FValues.SignalQuality := 100;
  FValues.ErrorCount := 0;
  FValues.LastPacketTime := 0;
  FIsRunning := False;
end;

procedure TDeviceSimulator.Start;
begin
  FIsRunning := True;
  GenerateNextValues;
end;

procedure TDeviceSimulator.Stop;
begin
  FIsRunning := False;
end;

function TDeviceSimulator.RandomRangeFloat(const AMin, AMax: Double): Double;
begin
  Result := AMin + (Random * (AMax - AMin));
end;

procedure TDeviceSimulator.GenerateNextValues;
begin
  FValues.Temperature := RandomRangeFloat(35.0, 95.0);
  FValues.RPM := 600 + Random(3001);
  FValues.Voltage := RandomRangeFloat(10.5, 14.8);
  FValues.Current := RandomRangeFloat(0.5, 25.0);
  FValues.SignalQuality := Random(101);

  if Random(100) < 8 then
    Inc(FValues.ErrorCount);

  FValues.LastPacketTime := Now;
end;

end.
