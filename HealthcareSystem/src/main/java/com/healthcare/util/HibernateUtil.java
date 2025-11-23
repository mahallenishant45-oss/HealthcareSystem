package com.healthcare.util;

import com.healthcare.model.Appointment;
import com.healthcare.model.Doctor;
import com.healthcare.model.MedicalRecord;
import com.healthcare.model.User;
import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.boot.registry.StandardServiceRegistryBuilder;
import org.hibernate.cfg.Configuration;
import org.hibernate.service.ServiceRegistry;

public class HibernateUtil {

    private static SessionFactory sessionFactory;

    static {
        try {
            // Create Configuration instance
            Configuration configuration = new Configuration();

            // Load hibernate.cfg.xml
            configuration.configure("hibernate.cfg.xml");

            // Add annotated entity classes
            configuration.addAnnotatedClass(User.class);
            configuration.addAnnotatedClass(Doctor.class);
            configuration.addAnnotatedClass(Appointment.class);
            configuration.addAnnotatedClass(MedicalRecord.class);

            // ServiceRegistry
            ServiceRegistry serviceRegistry = new StandardServiceRegistryBuilder()
                    .applySettings(configuration.getProperties())
                    .build();

            // Build SessionFactory
            sessionFactory = configuration.buildSessionFactory(serviceRegistry);

        } catch (Throwable ex) {
            System.err.println("SessionFactory creation failed: " + ex);
            throw new ExceptionInInitializerError(ex);
        }
    }

    public static SessionFactory getSessionFactory() {
        return sessionFactory;
    }

    public static Session openSession() {
        return sessionFactory.openSession();
    }

    public static Session getSession() {
        return sessionFactory.openSession();
    }

    public static void shutdown() {
        if (sessionFactory != null) {
            sessionFactory.close();
        }
    }
}
