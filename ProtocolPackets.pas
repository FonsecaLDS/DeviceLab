unit ProtocolPackets;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, DeviceSimulator;

type
  TProtocolPacketBuilder = class
  public
    class function BuildDevicePacket(const ADeviceID: string;
      const AValues: TDeviceValues): string; static;
  end;

implementation

class function TProtocolPacketBuilder.BuildDevicePacket(const ADeviceID: string;
  const AValues: TDeviceValues): string;
var
  FormatSettings: TFormatSettings;
begin
  FormatSettings := DefaultFormatSettings;
  FormatSettings.DecimalSeparator := '.';

  Result := Format('$DEV,%s,TEMP,%.1f,RPM,%d,VOLT,%.1f,CURR,%.1f,SIGNAL,%d,ERR,%d#',
    [
      ADeviceID,
      AValues.Temperature,
      AValues.RPM,
      AValues.Voltage,
      AValues.Current,
      AValues.SignalQuality,
      AValues.ErrorCount
    ],
    FormatSettings);
end;

end.
