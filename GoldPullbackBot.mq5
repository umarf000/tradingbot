//+------------------------------------------------------------------+
//| GoldPullbackBot.mq5                                            |
//|                        Copyright 2026, your name                  |
//|                                       https://www.mql5.com      |
//+------------------------------------------------------------------+

// Input parameters
input double riskRewardRatio = 3.0; // Risk-Reward Ratio
input double riskPerTrade = 0.01; // Risk per trade (1% of account balance)
input double lotSize = 0.01; // Initial lot size
input int emaFastPeriod = 9; // Fast EMA Period
input int emaSlowPeriod = 21; // Slow EMA Period
input string symbol = "XAUUSD"; // Trading symbol
input int timeFrame = PERIOD_M5; // Timeframe

double accountRisk; // Amount risked per trade
double stopLossPrice; // Stop loss price
double takeProfitPrice; // Take profit price

// Initialize the trading environment
int OnInit() {
    // Calculate risk amount based on account balance
    accountRisk = AccountBalance() * riskPerTrade;
    return(INIT_SUCCEEDED);
}

// Main trading loop
void OnTick() {
    if (ShouldOpenTrade()) {
        OpenTrade();
    }
}

// Check if we should open a trade
bool ShouldOpenTrade() {
    double emaFast = iMA(symbol, timeFrame, emaFastPeriod, 0, MODE_EMA, PRICE_CLOSE, 0);
    double emaSlow = iMA(symbol, timeFrame, emaSlowPeriod, 0, MODE_EMA, PRICE_CLOSE, 0);

    // Look for pullback conditions
    if (emaFast > emaSlow) {
        return true; // Buy Signal
    } else if (emaFast < emaSlow) {
        return true; // Sell Signal
    }
    return false;
}

// Open a trade
void OpenTrade() {
    double lot = NormalizeDouble(lotSize * accountRisk, 2);
    double price = Ask; // For buy orders

    // Calculate stop loss and take profit
    stopLossPrice = price - (2 * Point); // Placeholder calculation
    takeProfitPrice = price + (riskRewardRatio * (price - stopLossPrice));

    // Open the trade
    int handle = OrderSend(symbol, OP_BUY, lot, price, 3, stopLossPrice, takeProfitPrice, "GoldPullbackBot", 0, 0, clrGold);
    if (handle < 0) {
        Print("Error opening order: ", GetLastError());
    }
}

//+------------------------------------------------------------------+