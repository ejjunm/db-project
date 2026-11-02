package com.prampt.common.config;

import com.prampt.common.access.CAccess;
import com.prampt.common.access.CSessionAccess;
import com.prampt.customer.mapper.CustomerMapper;
import com.prampt.evaluation.mapper.EvaluationMapper;
import com.prampt.history.mapper.HistoryMapper;
import com.prampt.skill.mapper.SkillMapper;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.mybatis.spring.annotation.MapperScan;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;
import org.springframework.web.method.HandlerMethod;
import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
@Profile("oracle")
@MapperScan(basePackageClasses = {SkillMapper.class, CustomerMapper.class, HistoryMapper.class, EvaluationMapper.class})
public class CModuleConfiguration implements WebMvcConfigurer {
    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(new HandlerInterceptor() {
            @Override
            public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
                if (handler instanceof HandlerMethod method) {
                    CAccess access = method.getMethodAnnotation(CAccess.class);
                    if (access != null) CSessionAccess.require(request, access.managerOnly());
                }
                return true;
            }
        }).addPathPatterns("/api/**");
    }
}
