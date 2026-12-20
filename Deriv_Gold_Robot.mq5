
#property strict
#property version "1.00"

#include <Trade/Trade.mqh>
CTrade trade;

input double LotSize = 0.01;
input int StopLossPoints = 300;
input int TakeProfitPoints = 450;
input int FastEMA = 9;
input int SlowEMA = 21;
input int MaxSpreadPoints = 80;
input ulong MagicNumber = 20261220;

int fastHandle, slowHandle;
datetime lastBar = 0;

int OnInit()
{
   fastHandle = iMA(_Symbol, PERIOD_M1, FastEMA, 0, MODE_EMA, PRICE_CLOSE);
   slowHandle = iMA(_Symbol, PERIOD_M1, SlowEMA, 0, MODE_EMA, PRICE_CLOSE);

   if(fastHandle == INVALID_HANDLE || slowHandle == INVALID_HANDLE)
      return INIT_FAILED;

   trade.SetExpertMagicNumber(MagicNumber);
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   IndicatorRelease(fastHandle);
   IndicatorRelease(slowHandle);
}

void OnTick()
{
   datetime bar = iTime(_Symbol, PERIOD_M1, 0);
   if(bar == lastBar) return;
   lastBar = bar;

   if(PositionSelect(_Symbol)) return;

   if(SymbolInfoInteger(_Symbol, SYMBOL_SPREAD) > MaxSpreadPoints)
      return;

   double fast[3], slow[3];

   ArraySetAsSeries(fast, true);
   ArraySetAsSeries(slow, true);

   if(CopyBuffer(fastHandle, 0, 0, 3, fast) != 3) return;
   if(CopyBuffer(slowHandle, 0, 0, 3, slow) != 3) return;

   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);

   if(fast[2] <= slow[2] && fast[1] > slow[1])
   {
      double sl = NormalizeDouble(ask - StopLossPoints * point, digits);
      double tp = NormalizeDouble(ask + TakeProfitPoints * point, digits);
      trade.Buy(LotSize, _Symbol, 0, sl, tp, "Gold EMA Buy");
   }

   if(fast[2] >= slow[2] && fast[1] < slow[1])
   {
      double sl = NormalizeDouble(bid + StopLossPoints * point, digits);
      double tp = NormalizeDouble(bid - TakeProfitPoints * point, digits);
      trade.Sell(LotSize, _Symbol, 0, sl, tp, "Gold EMA Sell");
   }
}

