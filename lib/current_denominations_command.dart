import 'dart:async';
import 'dart:io';

import 'package:account_ledger_library/account_denominations_formatter.dart';
import 'package:account_ledger_library/models/account_denominations_model.dart';
import 'package:account_ledger_library/transaction_api.dart';
import 'package:args/command_runner.dart';

class CurrentDenominationsCommand extends Command {
  CurrentDenominationsCommand() {
    argParser.addOption(
      'user-id',
      help: 'User ID of the user',
    );
    argParser.addOption(
      'account-id',
      help: 'ID of the wallet account',
    );
  }

  @override
  String get description => 'Retrieves current denominations of a wallet account';

  @override
  String get name => 'CurrentDenominations';

  @override
  Future<void> run() async {
    bool invalidInput = false;

    int? parseIdentifier(String? value, String label) {
      if (value == null) {
        return null;
      }

      final int? parsedValue = int.tryParse(value);

      if (parsedValue == null || parsedValue <= 0) {
        stderr.writeln('$label must be a positive integer');
        invalidInput = true;
        return null;
      }

      return parsedValue;
    }

    final int? userId = parseIdentifier(
      argResults?['user-id'] as String?,
      'user-id',
    );
    final int? accountId = parseIdentifier(
      argResults?['account-id'] as String?,
      'account-id',
    );

    if (invalidInput) {
      exitCode = 64;
      return;
    }

    final AccountDenominationsWithExecutionStatusModel result =
        await runAccountLedgerCurrentDenominationsOperationWithIntIds(
      userId: userId,
      accountId: accountId,
    );

    if (!result.isOK) {
      stderr.writeln(result.error ?? 'Unable to retrieve account denominations');
      exitCode = 1;
      return;
    }

    final AccountDenominationsModel? data = result.data;

    if (data == null) {
      stderr.writeln('Malformed API response');
      exitCode = 1;
      return;
    }

    final String? formattedOutput = formatAccountDenominations(data);

    if (formattedOutput == null) {
      stderr.writeln('Malformed API response');
      exitCode = 1;
      return;
    }

    print(formattedOutput);
  }
}