unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  DeviceSimulator;

type
  TDeviceLabState = (dlsDisconnected, dlsConnected, dlsSimulating, dlsError);

  TForm1 = class(TForm)
    btnClearLogs: TButton;
    btnConnect: TButton;
    btnDisconnect: TButton;
    btnStartSimulation: TButton;
    btnStopSimulation: TButton;
    cbProtocolMode: TComboBox;
    edtDeviceID: TEdit;
    gbConnection: TGroupBox;
    gbControls: TGroupBox;
    gbDiagnostics: TGroupBox;
    gbLogs: TGroupBox;
    gbStatus: TGroupBox;
    lblApplicationTitle: TLabel;
    lblCurrent: TLabel;
    lblCurrentValue: TLabel;
    lblDeviceID: TLabel;
    lblErrorCount: TLabel;
    lblErrorCountValue: TLabel;
    lblLastPacket: TLabel;
    lblLastPacketValue: TLabel;
    lblProtocolMode: TLabel;
    lblRPM: TLabel;
    lblRPMValue: TLabel;
    lblSignalQuality: TLabel;
    lblSignalQualityValue: TLabel;
    lblState: TLabel;
    lblStateValue: TLabel;
    lblTemperature: TLabel;
    lblTemperatureValue: TLabel;
    lblVoltage: TLabel;
    lblVoltageValue: TLabel;
    memLogs: TMemo;
    SimulationTimer: TTimer;
    procedure btnClearLogsClick(Sender: TObject);
    procedure btnConnectClick(Sender: TObject);
    procedure btnDisconnectClick(Sender: TObject);
    procedure btnStartSimulationClick(Sender: TObject);
    procedure btnStopSimulationClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure SimulationTimerTimer(Sender: TObject);
  private
    FSimulator: TDeviceSimulator;
    FState: TDeviceLabState;
    procedure AppendLog(const AMessageType, AMessage: string);
    function CurrentDeviceID: string;
    function IsDeviceIDValid(const ADeviceID: string): Boolean;
    procedure SetDeviceLabState(const AState: TDeviceLabState);
    procedure UpdateDiagnosticDisplay;
    procedure UpdateButtonStates;
    procedure UpdateStateDisplay;
  public

  end;

var
  Form1: TForm1;

implementation

uses
  ProtocolPackets;

{$R *.lfm}

procedure TForm1.FormCreate(Sender: TObject);
begin
  FSimulator := TDeviceSimulator.Create;

  cbProtocolMode.Items.Clear;
  cbProtocolMode.Items.Add('Simulated');
  cbProtocolMode.Items.Add('TCP Placeholder');
  cbProtocolMode.Items.Add('UDP Placeholder');
  cbProtocolMode.ItemIndex := 0;

  edtDeviceID.Text := 'ENGINE_01';
  SimulationTimer.Enabled := False;
  SimulationTimer.Interval := 1000;

  SetDeviceLabState(dlsDisconnected);
  UpdateDiagnosticDisplay;
  AppendLog('INFO', 'Device simulator initialized');
end;

procedure TForm1.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FSimulator);
end;

procedure TForm1.btnConnectClick(Sender: TObject);
var
  DeviceID: string;
begin
  DeviceID := CurrentDeviceID;

  if not IsDeviceIDValid(DeviceID) then
  begin
    MessageDlg('Device ID is required and may contain only letters, numbers, underscore, or hyphen.',
      mtWarning, [mbOK], 0);
    edtDeviceID.SetFocus;
    Exit;
  end;

  if cbProtocolMode.ItemIndex < 0 then
  begin
    MessageDlg('Select a protocol mode before connecting.', mtWarning, [mbOK], 0);
    cbProtocolMode.SetFocus;
    Exit;
  end;

  SetDeviceLabState(dlsConnected);
  AppendLog('INFO', Format('Connected to %s using %s mode',
    [DeviceID, cbProtocolMode.Text]));

  if cbProtocolMode.ItemIndex > 0 then
    AppendLog('WARN', 'TCP/UDP communication is a placeholder; no network port was opened');
end;

procedure TForm1.btnDisconnectClick(Sender: TObject);
begin
  SimulationTimer.Enabled := False;
  FSimulator.Stop;
  SetDeviceLabState(dlsDisconnected);
  AppendLog('INFO', 'Device disconnected');
end;

procedure TForm1.btnStartSimulationClick(Sender: TObject);
begin
  if FState = dlsDisconnected then
  begin
    MessageDlg('Connect to a device before starting the simulation.', mtWarning, [mbOK], 0);
    Exit;
  end;

  if FState = dlsSimulating then
  begin
    AppendLog('WARN', 'Simulation is already running');
    Exit;
  end;

  try
    FSimulator.Start;
    SimulationTimer.Enabled := True;
    SetDeviceLabState(dlsSimulating);
    AppendLog('INFO', 'Simulation started');
    UpdateDiagnosticDisplay;
  except
    on E: Exception do
    begin
      SimulationTimer.Enabled := False;
      SetDeviceLabState(dlsError);
      AppendLog('ERROR', 'Unable to start simulation: ' + E.Message);
      MessageDlg('The simulation could not be started. Check the log for details.',
        mtError, [mbOK], 0);
    end;
  end;
end;

procedure TForm1.btnStopSimulationClick(Sender: TObject);
begin
  SimulationTimer.Enabled := False;
  FSimulator.Stop;
  SetDeviceLabState(dlsConnected);
  AppendLog('INFO', 'Simulation stopped');
end;

procedure TForm1.btnClearLogsClick(Sender: TObject);
begin
  memLogs.Clear;
  AppendLog('INFO', 'Logs cleared');
end;

procedure TForm1.SimulationTimerTimer(Sender: TObject);
var
  Packet: string;
begin
  try
    if FState <> dlsSimulating then
      Exit;

    FSimulator.GenerateNextValues;
    UpdateDiagnosticDisplay;

    Packet := TProtocolPacketBuilder.BuildDevicePacket(CurrentDeviceID, FSimulator.Values);
    AppendLog('TX', Packet);

    if Random(100) < 6 then
      AppendLog('ERROR', 'Simulated packet timeout')
    else
      AppendLog('RX', 'ACK');

    if FSimulator.Values.SignalQuality < 30 then
      AppendLog('WARN', 'Signal quality below recommended threshold');
  except
    on E: Exception do
    begin
      SimulationTimer.Enabled := False;
      FSimulator.Stop;
      SetDeviceLabState(dlsError);
      AppendLog('ERROR', 'Unexpected simulation error: ' + E.Message);
    end;
  end;
end;

procedure TForm1.AppendLog(const AMessageType, AMessage: string);
const
  MaxLogLines = 500;
begin
  memLogs.Lines.BeginUpdate;
  try
    memLogs.Lines.Add(Format('[%s] %-5s %s',
      [FormatDateTime('hh:nn:ss', Now), AMessageType, AMessage]));

    while memLogs.Lines.Count > MaxLogLines do
      memLogs.Lines.Delete(0);

    memLogs.SelStart := Length(memLogs.Text);
    memLogs.SelLength := 0;
  finally
    memLogs.Lines.EndUpdate;
  end;
end;

function TForm1.CurrentDeviceID: string;
begin
  Result := Trim(edtDeviceID.Text);
end;

function TForm1.IsDeviceIDValid(const ADeviceID: string): Boolean;
var
  I: Integer;
  Ch: Char;
begin
  Result := ADeviceID <> '';
  if not Result then
    Exit;

  for I := 1 to Length(ADeviceID) do
  begin
    Ch := ADeviceID[I];
    if not (Ch in ['A'..'Z', 'a'..'z', '0'..'9', '_', '-']) then
      Exit(False);
  end;
end;

procedure TForm1.SetDeviceLabState(const AState: TDeviceLabState);
begin
  FState := AState;
  UpdateStateDisplay;
  UpdateButtonStates;
end;

procedure TForm1.UpdateStateDisplay;
begin
  case FState of
    dlsDisconnected:
      lblStateValue.Caption := 'Disconnected';
    dlsConnected:
      lblStateValue.Caption := 'Connected';
    dlsSimulating:
      lblStateValue.Caption := 'Simulating';
    dlsError:
      lblStateValue.Caption := 'Error';
  end;
end;

procedure TForm1.UpdateButtonStates;
begin
  btnConnect.Enabled := FState in [dlsDisconnected, dlsError];
  btnDisconnect.Enabled := FState in [dlsConnected, dlsSimulating, dlsError];
  btnStartSimulation.Enabled := FState = dlsConnected;
  btnStopSimulation.Enabled := FState = dlsSimulating;
  edtDeviceID.Enabled := FState in [dlsDisconnected, dlsError];
  cbProtocolMode.Enabled := FState in [dlsDisconnected, dlsError];
end;

procedure TForm1.UpdateDiagnosticDisplay;
var
  Values: TDeviceValues;
begin
  Values := FSimulator.Values;

  lblTemperatureValue.Caption := FormatFloat('0.0 C', Values.Temperature);
  lblRPMValue.Caption := Format('%d rpm', [Values.RPM]);
  lblVoltageValue.Caption := FormatFloat('0.0 V', Values.Voltage);
  lblCurrentValue.Caption := FormatFloat('0.0 A', Values.Current);
  lblSignalQualityValue.Caption := Format('%d%%', [Values.SignalQuality]);
  lblErrorCountValue.Caption := IntToStr(Values.ErrorCount);

  if Values.LastPacketTime > 0 then
    lblLastPacketValue.Caption := FormatDateTime('hh:nn:ss', Values.LastPacketTime)
  else
    lblLastPacketValue.Caption := '-';
end;

end.

