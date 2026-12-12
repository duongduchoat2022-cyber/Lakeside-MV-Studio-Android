package vn.lakeside.mvstudio.core;
/** Android back navigation destinations, independent of platform UI. */
public final class NavigationPolicy {
 private NavigationPolicy(){}
 public static String back(String current){
    if("HOME".equals(current))return "EXIT_CONFIRM";
    if("TIMELINE".equals(current))return "MUSIC";
    return "HOME";
 }
}
