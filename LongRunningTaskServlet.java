package CK;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.*;
import java.util.concurrent.*;

/**
 * Câu 3c: Xử lý request với thời gian lớn mà không bị "request time out"
 * 
 * Giải pháp: Sử dụng AsyncContext để xử lý bất đồng bộ
 */
public class LongRunningTaskServlet extends HttpServlet {
    
    // Thread pool để xử lý các task dài
    private ExecutorService executorService;
    
    @Override
    public void init() throws ServletException {
        // Khởi tạo thread pool với 10 thread
        executorService = Executors.newFixedThreadPool(10);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Bắt đầu xử lý bất đồng bộ
        AsyncContext asyncContext = request.startAsync();
        asyncContext.setTimeout(0); // Không giới hạn timeout
        
        // Submit task vào thread pool
        executorService.submit(() -> {
            try {
                // Xử lý task dài ở đây (ví dụ: xử lý dữ liệu lớn)
                processLongRunningTask(asyncContext);
            } catch (Exception e) {
                asyncContext.getResponse().setStatus(500);
                e.printStackTrace();
            } finally {
                // Hoàn thành xử lý bất đồng bộ
                asyncContext.complete();
            }
        });
    }
    
    private void processLongRunningTask(AsyncContext asyncContext) throws IOException {
        HttpServletResponse response = (HttpServletResponse) asyncContext.getResponse();
        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();
        
        // Thực hiện công việc tốn thời gian
        // Ví dụ: xử lý dữ liệu lớn, convert file, train model, etc.
        out.println("<html><body>");
        out.println("<h1>Task đang được xử lý...</h1>");
        out.println("</body></html>");
        out.close();
    }
    
    @Override
    public void destroy() {
        if (executorService != null) {
            executorService.shutdown();
        }
    }
}

