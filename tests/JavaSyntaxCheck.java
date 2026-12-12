package vn.lakeside.mvstudio.tests;
import java.io.*;
import java.util.*;
import javax.tools.*;
import com.sun.source.util.JavacTask;
public class JavaSyntaxCheck {
  public static void main(String[] args)throws Exception {
    JavaCompiler compiler=ToolProvider.getSystemJavaCompiler();
    DiagnosticCollector<JavaFileObject> diagnostics=new DiagnosticCollector<>();
    StandardJavaFileManager fm=compiler.getStandardFileManager(diagnostics,null,null);
    Iterable<? extends JavaFileObject> files=fm.getJavaFileObjectsFromStrings(Arrays.asList(args));
    JavacTask task=(JavacTask)compiler.getTask(null,fm,diagnostics,
        Arrays.asList("-proc:none","-encoding","UTF-8"),null,files);
    task.parse();
    int errors=0;
    for(Diagnostic<? extends JavaFileObject> d:diagnostics.getDiagnostics()){
       if(d.getKind()==Diagnostic.Kind.ERROR) {
          errors++;
          System.err.printf("%s:%d:%d: %s%n",d.getSource().getName(),d.getLineNumber(),d.getColumnNumber(),d.getMessage(Locale.ENGLISH));
       }
    }
    if(errors!=0)System.exit(1);
    System.out.println("JAVA_SYNTAX_OK="+args.length+" source files.");
  }
}
