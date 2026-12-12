package vn.lakeside.mvstudio.tests;
import vn.lakeside.mvstudio.core.ToolbarNavigationPolicy;
/** V2.5.3: exercise the exact destination policy used by the UI button. */
public final class ToolbarBackDispatchTests {
 public static void main(String[]args){
   String[] pages={"PAIRS","MUSIC","CHOICE","COLLECTION","SHORT","TIMELINE","FILES","SETTINGS"};
   for(String page:pages){
       String dest=ToolbarNavigationPolicy.destination(page);
       if(!"HOME".equals(dest))throw new AssertionError(page+" => "+dest);
       System.out.println("BACK "+page+" -> "+dest);
   }
   if(!"EXIT_CONFIRM".equals(ToolbarNavigationPolicy.destination("HOME")))
       throw new AssertionError("HOME");
   try{
       ToolbarNavigationPolicy.destination("MISSPELLED");
       throw new AssertionError("Unknown page accepted");
   }catch(IllegalArgumentException expected){}
   System.out.println("TOOLBAR_BACK_DESTINATIONS_OK=10");
 }
}
