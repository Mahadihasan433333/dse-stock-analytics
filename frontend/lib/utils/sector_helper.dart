class SectorHelper {
  static const String allSectors = 'All Sectors';
  static const String banking = 'Banking';
  static const String pharma = 'Pharma & Chemicals';
  static const String textile = 'Textile & Garments';
  static const String engineering = 'Engineering';
  static const String energy = 'Fuel & Power';
  static const String insurance = 'Insurance';
  static const String mutualFunds = 'Mutual Funds';
  static const String foodServices = 'Food & Services';
  static const String itTelecom = 'IT & Telecom';

  static List<String> get sectors => [
        allSectors,
        banking,
        pharma,
        textile,
        engineering,
        energy,
        insurance,
        mutualFunds,
        foodServices,
        itTelecom,
      ];

  static String getSector(String ticker) {
    final t = ticker.toUpperCase();

    if (t.contains('MF') || t.contains('FUND') || t.endsWith('MF') || t == '1JANATAMF' || t == '1STPRIMFMF' || t == 'ABB1STMF' || t == 'TRUSTB1MF' || t == 'VAMLRBBF') {
      return mutualFunds;
    }
    if (t.contains('BANK') || t == 'UCB' || t == 'SOUTHEASTB' || t == 'TRUSTBANK' || t == 'UTTARABANK' || t == 'STANDBANKL') {
      return banking;
    }
    if (t.contains('INS') || t.contains('LIFE') || t == 'SONALILIFE' || t == 'SONARBAINS' || t == 'STANDARINS' || t == 'SUNLIFEINS' || t == 'TAKAFULINS' || t == 'UNIONINS' || t == 'UNITEDINS') {
      return insurance;
    }
    if (t.contains('PHARMA') || t.contains('DRUG') || t.contains('CHEM') || t == 'SQURPHARMA' || t == 'TECHNODRUG' || t == 'WATACHEM') {
      return pharma;
    }
    if (t.contains('TEX') || t.contains('SPIN') || t.contains('SPINNING') || t == 'TAMIJTEX' || t == 'TALLUSPIN' || t == 'TUNGHAI' || t == 'STYLECRAFT' || t == 'VFSTDL' || t == 'ZAHEENSPIN' || t == 'ZAHINTEX' || t == 'SONALIANSH' || t == 'SONALIPAPR') {
      return textile;
    }
    if (t.contains('POWER') || t.contains('GAS') || t == 'SUMITPOWER' || t == 'TITASGAS' || t == 'UPGDCL' || t == 'SPCL') {
      return energy;
    }
    if (t.contains('STEEL') || t.contains('CERAM') || t.contains('GLASS') || t == 'SSSTEEL' || t == 'SPCERAMICS' || t == 'STANCERAM' || t == 'USMANIAGL' || t == 'WALTONHIL') {
      return engineering;
    }
    if (t.contains('NET') || t.contains('TECH') || t == 'AAMRANET' || t == 'AAMRATECH' || t == 'GP') {
      return itTelecom;
    }
    if (t.contains('FOOD') || t.contains('HOTEL') || t == 'SONARGAON' || t == 'TOSRIFA' || t == 'UNILEVERCL' || t == 'UNIQUEHRL' || t == 'ZEALBANGLA') {
      return foodServices;
    }

    return 'General / Other';
  }
}
