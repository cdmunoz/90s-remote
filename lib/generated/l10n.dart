// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Classic Remote 90s`
  String get appTitle {
    return Intl.message(
      'Classic Remote 90s',
      name: 'appTitle',
      desc: 'App bar title shown on the home screen',
      args: [],
    );
  }

  /// `Sherwood RD-6105`
  String get homeSherwoodTitle {
    return Intl.message(
      'Sherwood RD-6105',
      name: 'homeSherwoodTitle',
      desc: 'Device card title for the Sherwood AV receiver',
      args: [],
    );
  }

  /// `AV Receiver · Volumen e inputs`
  String get homeSherwoodSubtitle {
    return Intl.message(
      'AV Receiver · Volumen e inputs',
      name: 'homeSherwoodSubtitle',
      desc: 'Device card subtitle for the Sherwood AV receiver',
      args: [],
    );
  }

  /// `Sony CDP-M202`
  String get homeSonyTitle {
    return Intl.message(
      'Sony CDP-M202',
      name: 'homeSonyTitle',
      desc: 'Device card title for the Sony CD player',
      args: [],
    );
  }

  /// `CD Player · Transport y navegación`
  String get homeSonySubtitle {
    return Intl.message(
      'CD Player · Transport y navegación',
      name: 'homeSonySubtitle',
      desc: 'Device card subtitle for the Sony CD player',
      args: [],
    );
  }

  /// `Sony CDP-M202`
  String get sonyCdpScreenTitle {
    return Intl.message(
      'Sony CDP-M202',
      name: 'sonyCdpScreenTitle',
      desc: 'App bar title for the Sony CDP screen',
      args: [],
    );
  }

  /// `Open / Close`
  String get sonyCdpOpenClose {
    return Intl.message(
      'Open / Close',
      name: 'sonyCdpOpenClose',
      desc: 'Button label for the CD tray open/close action',
      args: [],
    );
  }

  /// `Anterior`
  String get sonyCdpPrev {
    return Intl.message(
      'Anterior',
      name: 'sonyCdpPrev',
      desc: 'Button label for the previous track action',
      args: [],
    );
  }

  /// `Play`
  String get sonyCdpPlay {
    return Intl.message(
      'Play',
      name: 'sonyCdpPlay',
      desc: 'Button label for the play action',
      args: [],
    );
  }

  /// `Siguiente`
  String get sonyCdpNext {
    return Intl.message(
      'Siguiente',
      name: 'sonyCdpNext',
      desc: 'Button label for the next track action',
      args: [],
    );
  }

  /// `Pausa`
  String get sonyCdpPause {
    return Intl.message(
      'Pausa',
      name: 'sonyCdpPause',
      desc: 'Button label for the pause action',
      args: [],
    );
  }

  /// `Stop`
  String get sonyCdpStop {
    return Intl.message(
      'Stop',
      name: 'sonyCdpStop',
      desc: 'Button label for the stop action',
      args: [],
    );
  }

  /// `Sherwood RD-6105`
  String get sherwoodScreenTitle {
    return Intl.message(
      'Sherwood RD-6105',
      name: 'sherwoodScreenTitle',
      desc: 'App bar title for the Sherwood screen',
      args: [],
    );
  }

  /// `Power`
  String get sherwoodPower {
    return Intl.message(
      'Power',
      name: 'sherwoodPower',
      desc: 'Button label for the power toggle action',
      args: [],
    );
  }

  /// `Mute`
  String get sherwoodMute {
    return Intl.message(
      'Mute',
      name: 'sherwoodMute',
      desc: 'Button label for the mute toggle action',
      args: [],
    );
  }

  /// `Volumen`
  String get sherwoodSectionVolume {
    return Intl.message(
      'Volumen',
      name: 'sherwoodSectionVolume',
      desc: 'Section label for the volume controls',
      args: [],
    );
  }

  /// `Vol −`
  String get sherwoodVolDown {
    return Intl.message(
      'Vol −',
      name: 'sherwoodVolDown',
      desc: 'Button label for volume down',
      args: [],
    );
  }

  /// `Vol +`
  String get sherwoodVolUp {
    return Intl.message(
      'Vol +',
      name: 'sherwoodVolUp',
      desc: 'Button label for volume up',
      args: [],
    );
  }

  /// `Entrada`
  String get sherwoodSectionInput {
    return Intl.message(
      'Entrada',
      name: 'sherwoodSectionInput',
      desc: 'Section label for the input selector',
      args: [],
    );
  }

  /// `Modo Surround`
  String get sherwoodSectionSurround {
    return Intl.message(
      'Modo Surround',
      name: 'sherwoodSectionSurround',
      desc: 'Section label for the surround mode selector',
      args: [],
    );
  }

  /// `Configuración`
  String get settingsScreenTitle {
    return Intl.message(
      'Configuración',
      name: 'settingsScreenTitle',
      desc: 'App bar title for the settings screen',
      args: [],
    );
  }

  /// `Broadlink RM4 Mini`
  String get settingsBroadlinkSectionTitle {
    return Intl.message(
      'Broadlink RM4 Mini',
      name: 'settingsBroadlinkSectionTitle',
      desc: 'Settings section title for the Broadlink device',
      args: [],
    );
  }

  /// `Ingresa la IP del dispositivo en tu red WiFi local. Puedes encontrarla en la app Broadlink o en tu router.`
  String get settingsBroadlinkDesc {
    return Intl.message(
      'Ingresa la IP del dispositivo en tu red WiFi local. Puedes encontrarla en la app Broadlink o en tu router.',
      name: 'settingsBroadlinkDesc',
      desc: 'Help text explaining how to find the Broadlink device IP',
      args: [],
    );
  }

  /// `Dirección IP`
  String get settingsIpLabel {
    return Intl.message(
      'Dirección IP',
      name: 'settingsIpLabel',
      desc: 'Label for the IP address text field',
      args: [],
    );
  }

  /// `Guardar y probar conexión`
  String get settingsSaveAndTest {
    return Intl.message(
      'Guardar y probar conexión',
      name: 'settingsSaveAndTest',
      desc: 'Button label to save the IP and test the connection',
      args: [],
    );
  }

  /// `Conectando...`
  String get settingsConnecting {
    return Intl.message(
      'Conectando...',
      name: 'settingsConnecting',
      desc: 'Status text shown while testing the connection',
      args: [],
    );
  }

  /// `Conexión exitosa`
  String get settingsConnected {
    return Intl.message(
      'Conexión exitosa',
      name: 'settingsConnected',
      desc: 'Status text shown when the connection test succeeds',
      args: [],
    );
  }

  /// `Error desconocido`
  String get settingsUnknownError {
    return Intl.message(
      'Error desconocido',
      name: 'settingsUnknownError',
      desc: 'Fallback error message when no error detail is available',
      args: [],
    );
  }

  /// `Autenticación: el dispositivo no respondió. Verifica la IP y que esté en la misma red WiFi.`
  String get broadlinkAuthNoResponse {
    return Intl.message(
      'Autenticación: el dispositivo no respondió. Verifica la IP y que esté en la misma red WiFi.',
      name: 'broadlinkAuthNoResponse',
      desc: 'Broadlink auth error — no UDP response from the device',
      args: [],
    );
  }

  /// `Autenticación: el dispositivo rechazó el enlace. Desactiva el bloqueo (Lock device) en la app Broadlink.`
  String get broadlinkAuthDeviceLocked {
    return Intl.message(
      'Autenticación: el dispositivo rechazó el enlace. Desactiva el bloqueo (Lock device) en la app Broadlink.',
      name: 'broadlinkAuthDeviceLocked',
      desc:
          'Broadlink auth error — device rejected the handshake, usually because local lock is enabled in the Broadlink app',
      args: [],
    );
  }

  /// `Autenticación: respuesta sin payload. Habilita el control local/LAN en la app Broadlink.`
  String get broadlinkAuthNoPayload {
    return Intl.message(
      'Autenticación: respuesta sin payload. Habilita el control local/LAN en la app Broadlink.',
      name: 'broadlinkAuthNoPayload',
      desc:
          'Broadlink auth error — device responded with header only, no encrypted payload',
      args: [],
    );
  }

  /// `Autenticación: payload demasiado corto. El firmware del dispositivo podría no estar soportado.`
  String get broadlinkAuthPayloadTooShort {
    return Intl.message(
      'Autenticación: payload demasiado corto. El firmware del dispositivo podría no estar soportado.',
      name: 'broadlinkAuthPayloadTooShort',
      desc:
          'Broadlink auth error — decrypted payload is shorter than expected, suggests unsupported firmware',
      args: [],
    );
  }

  /// `Autenticación: error de red.`
  String get broadlinkAuthNetwork {
    return Intl.message(
      'Autenticación: error de red.',
      name: 'broadlinkAuthNetwork',
      desc: 'Broadlink auth error — socket exception',
      args: [],
    );
  }

  /// `Autenticación: error inesperado.`
  String get broadlinkAuthUnexpected {
    return Intl.message(
      'Autenticación: error inesperado.',
      name: 'broadlinkAuthUnexpected',
      desc: 'Broadlink auth error — uncaught exception',
      args: [],
    );
  }

  /// `Envío IR: el dispositivo no respondió.`
  String get broadlinkSendNoResponse {
    return Intl.message(
      'Envío IR: el dispositivo no respondió.',
      name: 'broadlinkSendNoResponse',
      desc: 'Broadlink IR send error — no response from device',
      args: [],
    );
  }

  /// `Envío IR: el dispositivo devolvió un error.`
  String get broadlinkSendDeviceError {
    return Intl.message(
      'Envío IR: el dispositivo devolvió un error.',
      name: 'broadlinkSendDeviceError',
      desc: 'Broadlink IR send error — device returned a non-zero error code',
      args: [],
    );
  }

  /// `Envío IR: error de red.`
  String get broadlinkSendNetwork {
    return Intl.message(
      'Envío IR: error de red.',
      name: 'broadlinkSendNetwork',
      desc: 'Broadlink IR send error — socket exception',
      args: [],
    );
  }

  /// `Envío IR: error inesperado.`
  String get broadlinkSendUnexpected {
    return Intl.message(
      'Envío IR: error inesperado.',
      name: 'broadlinkSendUnexpected',
      desc: 'Broadlink IR send error — uncaught exception',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'es', countryCode: 'MX'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
