defmodule BankingAppWeb.TestController do
  use BankingAppWeb, :controller

  def index(conn, _params) do
    html_content = """
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Banking App - GraphQL Interface</title>
        <style>
            * { box-sizing: border-box; margin: 0; padding: 0; }
            body { 
                font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
                background: #f5f7fa;
                padding: 20px;
            }
            .container { max-width: 1200px; margin: 0 auto; background: white; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); overflow: hidden; }
            .header { background: #2563eb; color: white; padding: 20px; text-align: center; }
            .content { display: grid; grid-template-columns: 1fr 1fr; gap: 0; min-height: 600px; }
            .left-panel { border-right: 1px solid #e5e7eb; }
            .panel-header { background: #f9fafb; padding: 15px; border-bottom: 1px solid #e5e7eb; font-weight: 600; color: #374151; }
            .examples { padding: 20px; }
            .example { margin-bottom: 15px; padding: 15px; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 6px; }
            .example h4 { color: #1e40af; margin-bottom: 8px; font-size: 14px; }
            .example pre { background: #1f2937; color: #f9fafb; padding: 10px; border-radius: 4px; font-size: 12px; margin: 8px 0; overflow-x: auto; }
            .example button { background: #2563eb; color: white; border: none; padding: 8px 16px; border-radius: 4px; cursor: pointer; font-size: 12px; }
            .example button:hover { background: #1d4ed8; }
            .query-panel { padding: 20px; }
            textarea { width: 100%; height: 200px; padding: 12px; border: 1px solid #d1d5db; border-radius: 6px; font-family: 'Monaco', 'Menlo', monospace; font-size: 14px; resize: vertical; }
            .run-button { background: #059669; color: white; border: none; padding: 12px 24px; border-radius: 6px; cursor: pointer; font-weight: 600; margin-top: 10px; }
            .run-button:hover { background: #047857; }
            .result { margin-top: 20px; padding: 15px; border: 1px solid #d1d5db; border-radius: 6px; background: #f9fafb; }
            .result pre { background: #1f2937; color: #f9fafb; padding: 15px; border-radius: 4px; overflow-x: auto; font-size: 13px; line-height: 1.4; }
            .loading { color: #6366f1; font-style: italic; }
            .error { color: #dc2626; background: #fef2f2; border-color: #fecaca; }
            .accounts-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 15px; margin: 15px 0; }
            .account-card { background: white; border: 1px solid #e5e7eb; border-radius: 6px; padding: 15px; }
            .account-id { font-weight: 600; color: #1f2937; }
            .account-holder { color: #6b7280; margin: 5px 0; }
            .account-balance { font-size: 20px; font-weight: 700; color: #059669; }
            .account-status { display: inline-block; padding: 2px 8px; border-radius: 12px; font-size: 12px; background: #dcfce7; color: #166534; }
        </style>
    </head>
    <body>
        <div class="container">
            <div class="header">
                <h1>🏦 Banking App GraphQL Interface</h1>
                <p>Test your banking operations with a simple web interface</p>
            </div>
            
            <div class="content">
                <div class="left-panel">
                    <div class="panel-header">Quick Operations</div>
                    <div class="examples">
                        <div class="example">
                            <h4>📊 List All Accounts</h4>
                            <pre>query {
      accounts {
        accountId
        accountHolder
        balance
        status
      }
    }</pre>
                            <button onclick="runQuery('query { accounts { accountId accountHolder balance status } }')">List Accounts</button>
                        </div>
                        
                        <div class="example">
                            <h4>➕ Create Account</h4>
                            <pre>mutation {
      openAccount(input: {
        accountId: "new-account"
        accountHolder: "Your Name"
        initialBalance: 1000
      }) {
        accountId accountHolder balance status
      }
    }</pre>
                            <button onclick="createAccount()">Create Account</button>
                        </div>
                        
                        <div class="example">
                            <h4>💰 Deposit Money</h4>
                            <pre>mutation {
      depositMoney(input: {
        accountId: "account-id"
        amount: 500
      }) {
        accountId balance
      }
    }</pre>
                            <button onclick="depositMoney()">Deposit Money</button>
                        </div>
                        
                        <div class="example">
                            <h4>💸 Withdraw Money</h4>
                            <pre>mutation {
      withdrawMoney(input: {
        accountId: "account-id"
        amount: 200
      }) {
        accountId balance
      }
    }</pre>
                            <button onclick="withdrawMoney()">Withdraw Money</button>
                        </div>
                        
                        <div class="example">
                            <h4>🔄 Transfer Money</h4>
                            <pre>mutation {
      transferMoney(input: {
        fromAccountId: "from-id"
        toAccountId: "to-id"
        amount: 300
      })
    }</pre>
                            <button onclick="transferMoney()">Transfer Money</button>
                        </div>
                    </div>
                </div>
                
                <div class="right-panel">
                    <div class="panel-header">Custom Query</div>
                    <div class="query-panel">
                        <textarea id="query" placeholder="Enter your GraphQL query or mutation here...">query {
      accounts {
        accountId
        accountHolder
        balance
        status
      }
    }</textarea>
                        <button class="run-button" onclick="runCustomQuery()">Run Query</button>
                        
                        <div class="result" id="result">
                            <div class="loading">Click "List Accounts" or "Run Query" to see results...</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <script>
            function runQuery(query) {
                const resultDiv = document.getElementById('result');
                resultDiv.innerHTML = '<div class="loading">Running query...</div>';
                
                fetch('/api/graphql', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                    },
                    body: JSON.stringify({ query: query })
                })
                .then(response => response.json())
                .then(data => {
                    if (data.data && data.data.accounts) {
                        displayAccounts(data.data.accounts);
                    } else {
                        displayResult(data);
                    }
                })
                .catch(error => {
                    resultDiv.innerHTML = '<div class="error">Error: ' + error.message + '</div>';
                });
            }
            
            function runCustomQuery() {
                const query = document.getElementById('query').value;
                runQuery(query);
            }
            
            function createAccount() {
                const accountId = prompt('Enter account ID:', 'account-' + Date.now());
                const accountHolder = prompt('Enter account holder name:', 'New User');
                const initialBalance = prompt('Enter initial balance:', '1000');
                
                if (accountId && accountHolder && initialBalance) {
                    const query = `mutation { 
                        openAccount(input: { 
                            accountId: "${accountId}", 
                            accountHolder: "${accountHolder}", 
                            initialBalance: ${initialBalance} 
                        }) { 
                            accountId accountHolder balance status 
                        } 
                    }`;
                    runQuery(query);
                }
            }
            
            function depositMoney() {
                const accountId = prompt('Enter account ID:');
                const amount = prompt('Enter amount to deposit:');
                
                if (accountId && amount) {
                    const query = `mutation { 
                        depositMoney(input: { 
                            accountId: "${accountId}", 
                            amount: ${amount} 
                        }) { 
                            accountId balance 
                        } 
                    }`;
                    runQuery(query);
                }
            }
            
            function withdrawMoney() {
                const accountId = prompt('Enter account ID:');
                const amount = prompt('Enter amount to withdraw:');
                
                if (accountId && amount) {
                    const query = `mutation { 
                        withdrawMoney(input: { 
                            accountId: "${accountId}", 
                            amount: ${amount} 
                        }) { 
                            accountId balance 
                        } 
                    }`;
                    runQuery(query);
                }
            }
            
            function transferMoney() {
                const fromAccount = prompt('From account ID:');
                const toAccount = prompt('To account ID:');
                const amount = prompt('Amount to transfer:');
                
                if (fromAccount && toAccount && amount) {
                    const query = `mutation { 
                        transferMoney(input: { 
                            fromAccountId: "${fromAccount}", 
                            toAccountId: "${toAccount}", 
                            amount: ${amount} 
                        }) 
                    }`;
                    runQuery(query);
                }
            }
            
            function displayAccounts(accounts) {
                const resultDiv = document.getElementById('result');
                let html = '<h3>💳 Bank Accounts (' + accounts.length + ' total)</h3>';
                html += '<div class="accounts-grid">';
                
                accounts.forEach(account => {
                    html += `
                        <div class="account-card">
                            <div class="account-id">🆔 ${account.accountId}</div>
                            <div class="account-holder">👤 ${account.accountHolder}</div>
                            <div class="account-balance">💰 $${account.balance.toLocaleString()}</div>
                            <div class="account-status">${account.status}</div>
                        </div>
                    `;
                });
                
                html += '</div>';
                resultDiv.innerHTML = html;
            }
            
            function displayResult(data) {
                const resultDiv = document.getElementById('result');
                if (data.errors) {
                    resultDiv.innerHTML = '<div class="error"><pre>' + JSON.stringify(data, null, 2) + '</pre></div>';
                } else {
                    resultDiv.innerHTML = '<pre>' + JSON.stringify(data, null, 2) + '</pre>';
                }
            }
            
            // Load accounts on page load
            window.onload = function() {
                runQuery('query { accounts { accountId accountHolder balance status } }');
            };
        </script>
    </body>
    </html>
    """
    
    conn
    |> put_resp_content_type("text/html")
    |> send_resp(200, html_content)
  end
end