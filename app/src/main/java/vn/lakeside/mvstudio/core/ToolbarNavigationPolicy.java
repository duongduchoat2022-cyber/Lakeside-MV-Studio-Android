package vn.lakeside.mvstudio.core;

/**
 * V2.5.3: toolbar Back goes to HOME from every top-level feature.
 * The system Back gesture keeps using the separate existing NavigationPolicy.
 */
public final class ToolbarNavigationPolicy {
    private ToolbarNavigationPolicy(){}
    public static String destination(String visibleScreen){
        if("HOME".equals(visibleScreen))return "EXIT_CONFIRM";
        switch(visibleScreen){
            case "PAIRS":
            case "MUSIC":
            case "CHOICE":
            case "COLLECTION":
            case "SHORT":
            case "TIMELINE":
            case "FILES":
            case "SETTINGS":
                return "HOME";
            default:
                throw new IllegalArgumentException("Unknown screen: "+visibleScreen);
        }
    }
}
