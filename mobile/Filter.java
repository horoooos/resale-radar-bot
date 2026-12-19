package ru.radar.avitoalerts;
import java.util.regex.*;
import java.util.Locale;
class Filter {
  static String[] extract(String text){
    String s=text.toLowerCase(Locale.ROOT).replace('\u00a0',' ').replace('\u202f',' ');
    if(Pattern.compile("сообщени|написал|чат|парол|вход|код |доставк[аи] заказа|оплат|подтвержд|звонок").matcher(s).find())return null;
    boolean saved=Pattern.compile("нов[а-я]+ (?:объявлен|предложен)|сохран[её]нн[а-я]+ поис|по вашему запросу|по вашему поиску").matcher(s).find();
    Matcher model=Pattern.compile("(?:iphone|айфон|samsung(?: galaxy)?|redmi(?: note)?|poco|xiaomi|realme|tecno(?: spark)?|honor|google pixel) [a-z]?\\d{1,3}[a-z]?(?: pro max| pro| plus| mini| ultra)?").matcher(s);
    Matcher price=Pattern.compile("(?<![\\d ])(\\d{1,3} ?\\d{3}|\\d{3})\\s*(?:₽|руб)").matcher(s.replaceAll("(?<!\\d) (?=\\d)","\n"));
    if(model.find()&&price.find())return new String[]{model.group(),Integer.toString(Integer.parseInt(price.group(1).replace(" ","")))};
    return saved?new String[]{"","0"}:null;
  }
  public static void main(String[] args){
    if(!"14500".equals(extract("iPhone 13 Pro · 14 500 ₽")[1])||extract("Вам написали: iPhone 13 14500 ₽")!=null||
       extract("Код входа 123456")!=null||extract("Новые объявления по вашему поиску")==null)throw new AssertionError();
  }
}
