package vn.lakeside.mvstudio.tests;
import vn.lakeside.mvstudio.core.NavigationPolicy;
/** Expected Back destinations shared by button and unchanged Android gesture handler. */
public final class NavigationButtonTests {
 public static void main(String[]args) {
  String[]screens={"PAIRS","MUSIC","SHORT","CHOICE","COLLECTION","FILES","SETTINGS"};
  for(String s:screens)
   if(!"HOME".equals(NavigationPolicy.back(s)))throw new AssertionError(s);
  if(!"MUSIC".equals(NavigationPolicy.back("TIMELINE")))
   throw new AssertionError("TIMELINE");
  if(!"EXIT_CONFIRM".equals(NavigationPolicy.back("HOME")))
   throw new AssertionError("HOME");
  System.out.println("NAVIGATION_DESTINATIONS_OK="+(screens.length+2));
 }
}
