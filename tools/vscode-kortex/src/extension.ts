import { execFile } from 'child_process';
import * as vscode from 'vscode';

const outputChannel = vscode.window.createOutputChannel('Kortex');

function getWorkspaceRoot(uri?: vscode.Uri): string | undefined {
  if (uri) {
    const folder = vscode.workspace.getWorkspaceFolder(uri);
    if (folder) return folder.uri.fsPath;
  }
  return vscode.workspace.workspaceFolders?.[0]?.uri.fsPath;
}

function runKortexCommand(args: string[], cwd?: string): void {
  const workdir = cwd ?? getWorkspaceRoot();
  if (!workdir) {
    vscode.window.showErrorMessage('Kortex: Open a workspace folder first.');
    return;
  }

  outputChannel.show(true);
  outputChannel.appendLine(`> kortex ${args.join(' ')}`);

  execFile('kortex', args, { cwd: workdir }, (error, stdout, stderr) => {
    if (stdout) outputChannel.appendLine(stdout.trimEnd());
    if (stderr) outputChannel.appendLine(stderr.trimEnd());
    if (error) {
      vscode.window.showErrorMessage(`Kortex failed: ${error.message}`);
      return;
    }
    vscode.window.showInformationMessage(`Kortex: ${args[0]} completed.`);
  });
}

async function promptAndRun(
  command: string,
  prompts: { label: string; placeHolder: string }[],
  uri?: vscode.Uri,
): Promise<void> {
  const values: string[] = [];
  for (const p of prompts) {
    const value = await vscode.window.showInputBox({
      prompt: p.label,
      placeHolder: p.placeHolder,
      ignoreFocusOut: true,
    });
    if (!value || !value.trim()) return;
    values.push(value.trim());
  }
  runKortexCommand([command, ...values], getWorkspaceRoot(uri));
}

export function activate(context: vscode.ExtensionContext): void {
  context.subscriptions.push(
    vscode.commands.registerCommand('kortex.createApp', (uri?: vscode.Uri) =>
      promptAndRun(
        'create',
        [{ label: 'App name (snake_case)', placeHolder: 'my_app' }],
        uri,
      ),
    ),
    vscode.commands.registerCommand('kortex.createModule', (uri?: vscode.Uri) =>
      promptAndRun(
        'module',
        [{ label: 'Module name (snake_case)', placeHolder: 'orders' }],
        uri,
      ),
    ),
    vscode.commands.registerCommand('kortex.createFeature', (uri?: vscode.Uri) =>
      promptAndRun(
        'feature',
        [
          { label: 'Module name', placeHolder: 'orders' },
          { label: 'Feature name', placeHolder: 'cancel_order' },
        ],
        uri,
      ),
    ),
    vscode.commands.registerCommand('kortex.createPage', (uri?: vscode.Uri) =>
      promptAndRun(
        'page',
        [
          { label: 'Module name', placeHolder: 'orders' },
          { label: 'Page name', placeHolder: 'order_detail' },
        ],
        uri,
      ),
    ),
    vscode.commands.registerCommand('kortex.createService', (uri?: vscode.Uri) =>
      promptAndRun(
        'service',
        [
          { label: 'Module name', placeHolder: 'orders' },
          { label: 'Service name', placeHolder: 'payment' },
        ],
        uri,
      ),
    ),
    vscode.commands.registerCommand(
      'kortex.createRepository',
      (uri?: vscode.Uri) =>
        promptAndRun(
          'repository',
          [
            { label: 'Module name', placeHolder: 'orders' },
            { label: 'Repository name', placeHolder: 'order' },
          ],
          uri,
        ),
    ),
    vscode.commands.registerCommand('kortex.createUsecase', (uri?: vscode.Uri) =>
      promptAndRun(
        'usecase',
        [
          { label: 'Module name', placeHolder: 'orders' },
          { label: 'Feature name', placeHolder: 'checkout' },
          { label: 'Usecase name', placeHolder: 'pay_order' },
        ],
        uri,
      ),
    ),
    vscode.commands.registerCommand('kortex.doctor', (uri?: vscode.Uri) =>
      runKortexCommand(['doctor', '--no-color'], getWorkspaceRoot(uri)),
    ),
  );
}

export function deactivate(): void {}
