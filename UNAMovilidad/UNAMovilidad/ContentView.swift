//
//  ContentView.swift
//  UNI-Ntercambio
//
//  Created by Kevin Mendoza Rosas on 25/03/26.
//

import SwiftUI
import Combine
import UIKit
import PhotosUI

// MARK: - ROOT VIEW
let brandPurple = Color(red: 127/255, green: 85/255, blue: 192/255)
let subtlePurpleBackground = brandPurple.opacity(0.06)

// MARK: - 3. VISTA RAÍZ
struct RootView: View {
    @StateObject private var session = SessionViewModel()
    
    var body: some View {
        Group {
            if session.isLoggedIn {
                MainTabView()
                    .environmentObject(session)
            } else {
                LoginView()
                    .environmentObject(session)
            }
        }
        // TRUCO GLOBAL: Esto escucha los toques en toda la app
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}

// MARK: - SESSION VIEW MODEL

final class SessionViewModel: ObservableObject {
    @Published var isLoggedIn: Bool = false
    @Published var currentStudent: Student? = nil
    @Published var loginErrorMessage: String = ""

    func login(accountNumber: String, password: String, birthDate: Date) {
        let validAccount = "123456789"
        let validPassword = "fca2026"

        let calendar = Calendar.current
        let validBirthDate = calendar.date(from: DateComponents(year: 2005, month: 6, day: 20)) ?? Date()

        if accountNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
            password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            loginErrorMessage = "Completa todos los campos."
            return
        }

        guard accountNumber == validAccount,
              password == validPassword,
              calendar.isDate(birthDate, inSameDayAs: validBirthDate) else {
            loginErrorMessage = "Datos incorrectos. Verifica número de cuenta, contraseña o fecha de nacimiento."
            return
        }

        currentStudent = Student(
            name: "Kevin Mendoza Rosas",
            accountNumber: validAccount,
            career: "Informática",
            semester: 6,
            average: 9.2,
            baseInterests: ["IA", "Desarrollo móvil", "Negocios digitales"],
            customInterests: "Inteligencia artificial, desarrollo móvil, innovación educativa y tecnología aplicada a procesos universitarios.",
            background: "Estudiante con interés en tecnología, productos digitales y mejora de experiencia de usuario dentro del entorno universitario.",
            goals: "Realizar un intercambio que fortalezca mi perfil en tecnología e innovación, cursar materias alineadas a IA y desarrollo, y ampliar mi visión internacional."
        )

        loginErrorMessage = ""
        isLoggedIn = true
    }

    func logout() {
        currentStudent = nil
        isLoggedIn = false
    }
}

// MARK: - MODELS

final class Student: ObservableObject {
    let id = UUID()
    let name: String
    let accountNumber: String
    let career: String
    let semester: Int
    let average: Double
    let baseInterests: [String]

    @Published var customInterests: String
    @Published var background: String
    @Published var goals: String

    init(
        name: String,
        accountNumber: String,
        career: String,
        semester: Int,
        average: Double,
        baseInterests: [String],
        customInterests: String,
        background: String,
        goals: String
    ) {
        self.name = name
        self.accountNumber = accountNumber
        self.career = career
        self.semester = semester
        self.average = average
        self.baseInterests = baseInterests
        self.customInterests = customInterests
        self.background = background
        self.goals = goals
    }
}

struct NewsItem: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let date: String
}

struct ExchangeUniversity: Identifiable {
    let id = UUID()
    let continent: String
    let country: String
    let universityName: String
    let imageURL: String
    let strongAreas: [String]
    let description: String
    let sampleSubjects: [String]
    let minAverage: Double
}

enum StepStatus: String, CaseIterable {
    case pending = "Pendiente"
    case current = "En curso"
    case completed = "Completado"
    
    var color: Color {
        switch self {
        case .pending: return .gray
        case .current: return .orange
        case .completed: return .green
        }
    }
    var icon: String {
        switch self {
        case .pending: return "circle"
        case .current: return "clock.fill"
        case .completed: return "checkmark.circle.fill"
        }
    }
}

struct ProcedureStep: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    var status: StepStatus
    let dueDate: String
    let commonMistake: String
}
struct SubjectEquivalence: Identifiable {
    let id = UUID()
    let fcaSubject: String
    let externalSubject: String
    let matchLevel: Double // Cambiado a Double para la barra (0.0 a 1.0)
    let iconName: String   // Para el icono del nodo
}

struct CommunityPost: Identifiable {
    let id = UUID()
    let author: String
    let university: String
    let content: String
    let videoURL: String?
    let likes: Int
}

// MARK: - MOCK DATA

let mockNews: [NewsItem] = [
    NewsItem(
        title: "Convocatoria abierta",
        subtitle: "Consulta fechas, requisitos y documentación para movilidad internacional 2026.",
        date: "25 marzo"
    ),
    NewsItem(
        title: "Nuevos destinos",
        subtitle: "Se integran más opciones con enfoque en tecnología, innovación y negocios.",
        date: "26 marzo"
    ),
    NewsItem(
        title: "Sesión informativa",
        subtitle: "Habrá orientación para alumnos sobre intercambio, requisitos y validación de materias.",
        date: "28 marzo"
    )
]

let mockUniversities: [ExchangeUniversity] = [
    ExchangeUniversity(
        continent: "Europa",
        country: "España",
        universityName: "Universidad de Barcelona",
        imageURL: "https://upload.wikimedia.org/wikipedia/commons/thumb/9/9f/UNIVERSIDAD_DE_BARCELONA_%2814%29.JPG/640px-UNIVERSIDAD_DE_BARCELONA_%2814%29.JPG",
        strongAreas: ["Negocios digitales", "Innovación", "Tecnología"],
        description: "Buena opción para estudiantes interesados en innovación, tecnología aplicada y entorno internacional.",
        sampleSubjects: ["Business Analytics", "Innovación Digital", "Gestión Tecnológica"],
        minAverage: 9.5
    ),
    ExchangeUniversity(
        continent: "América",
        country: "Argentina",
        universityName: "Universidad de Buenos Aires",
        imageURL: "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSHNt3Fxd2daHPAFA0_4iQy1JKp5A0ctrf7ug&s",
        strongAreas: ["Economía", "Gestión", "Tecnología"],
        description: "Opción sólida para perfiles con interés en gestión y sistemas de información.",
        sampleSubjects: ["Sistemas de Información", "Gestión Estratégica", "Análisis Organizacional"],
        minAverage: 8.0
    ),
    ExchangeUniversity(
        continent: "Europa",
        country: "Francia",
        universityName: "Université Paris-Saclay",
        imageURL: "https://upload.wikimedia.org/wikipedia/commons/thumb/f/f9/International_University_In_France_%2852131516837%29.jpg/640px-International_University_In_France_%2852131516837%29.jpg",
        strongAreas: ["Ciencia", "Tecnología", "Investigación"],
        description: "Universidad con perfil fuerte en ciencia y tecnología, ideal para estudiantes con interés en innovación, análisis y transformación digital.",
        sampleSubjects: ["Data Science", "Software Engineering", "Digital Transformation"],
        minAverage: 8.7
    ),
    ExchangeUniversity(
        continent: "Asia",
        country: "Corea del Sur",
        universityName: "Korea University",
        imageURL: "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQcu4mXVQOjzwpXMSUq7GuDJr8azatYFC8Vog&s",
        strongAreas: ["Tecnología", "Negocios", "Innovación"],
        description: "Entorno internacional con enfoque fuerte en negocios, tecnología y visión global.",
        sampleSubjects: ["AI Applications", "Global Business", "Innovation Strategy"],
        minAverage: 8.6
    )
]

let initialProcedureSteps: [ProcedureStep] = [
    ProcedureStep(title: "Consultar convocatoria", description: "Revisa fechas, requisitos y universidades disponibles.", status: .completed, dueDate: "30 marzo", commonMistake: "No revisar toda la convocatoria completa."),
        ProcedureStep(title: "Validar perfil académico", description: "Confirma si tu promedio, semestre y carrera cumplen con los criterios del intercambio.", status: .current, dueDate: "2 abril", commonMistake: "Asumir que el promedio general basta sin revisar criterios particulares."),
        ProcedureStep(title: "Elegir universidad destino", description: "Compara universidades, fortalezas académicas y posibles materias.", status: .pending, dueDate: "5 abril", commonMistake: "Elegir solo por país y no por plan de estudios."),
        ProcedureStep(title: "Revisar equivalencia de materias", description: "Analiza qué materias podrían validarse al regresar a FCA.", status: .pending, dueDate: "7 abril", commonMistake: "No validar materias antes de postularse."),
        ProcedureStep(title: "Preparar documentación", description: "Integra formularios, historial académico y requisitos administrativos.", status: .pending, dueDate: "10 abril", commonMistake: "Entregar documentos incompletos o con formatos incorrectos."),
        ProcedureStep(title: "Dar seguimiento", description: "Consulta resultados y próximos pasos del proceso.", status: .pending, dueDate: "15 abril", commonMistake: "Pensar que el proceso termina al enviar documentos.")
]

let mockEquivalences: [SubjectEquivalence] = [
    // Datos de su imagen image_c1b2ec.png
    SubjectEquivalence(fcaSubject: "5521 | Telecomunicaciones II | 4to", externalSubject: "0087 | IT Systems II | 5to", matchLevel: 0.95, iconName: "antenna.radiowaves.left.and.right"),
    SubjectEquivalence(fcaSubject: "2321 | Finanzas | 5to", externalSubject: "0087 | Bussines Finances | 3ro", matchLevel: 0.85, iconName: "chart.line.uptrend.xyaxis"),
    // Agregamos un par más para llenar el grid
    SubjectEquivalence(fcaSubject: "1422 | Inteligencia Artificial | 6to", externalSubject: "0991 | Machine Learning | 5to", matchLevel: 0.90, iconName: "cpu.fill"),
    SubjectEquivalence(fcaSubject: "1533 | Bases de Datos | 3ro", externalSubject: "0882 | Advanced DB | 4to", matchLevel: 0.75, iconName: "database.fill")
]

let mockPosts: [CommunityPost] = [
    CommunityPost(
        author: "Andrea R.",
        university: "Universidad de Barcelona",
        content: "Mi recomendación es revisar equivalencias desde el inicio. Eso me ahorró muchísimo tiempo y varias vueltas absurdas.",
        videoURL: "https://youtu.be/AzHJzZV4seU?si=EO2ZuvNlBpTwRcRt",
        likes: 34
    ),
    CommunityPost(
        author: "Luis M.",
        university: "Tecnológico de Monterrey",
        content: "Sí conviene preparar todos los documentos antes de que abra la convocatoria. Parece obvio, pero medio mundo lo deja al final.",
        videoURL: "https://youtu.be/noSNPamGEPM?si=js0tyvQGLwd5FJ1s",
        likes: 21
    ),
    CommunityPost(
        author: "Sofía P.",
        university: "Universidad de Buenos Aires",
        content: "La experiencia fue muy buena. Lo más pesado fue entender el proceso, no el intercambio en sí.",
        videoURL: "https://youtu.be/pgb4uKFUids?si=LaFlzUEbtfKi_uNb",
        likes: 29
    ),
    CommunityPost(
        author: "Mariana T.",
        university: "Korea University",
        content: "Investigar el enfoque académico de cada universidad sí cambia totalmente tu decisión. No se trata solo del país.",
        videoURL: "https://youtu.be/Nxpx4n-y41E?si=tT5jVXvJT0IbFvb_",
        likes: 18
    ),
    CommunityPost(
        author: "Carlos G.",
        university: "Université Paris-Saclay",
        content: "Lo mejor fue entender desde antes qué materias me podían servir al regresar. Eso te da mucha más claridad.",
        videoURL: "https://youtu.be/MTv3EiKxQNc?si=k9XQPRWj-E4ypTYz",
        likes: 25
    )
]

// MARK: - 9. VISTA: REQUISITOS GENERALES
struct GeneralRequirementsView: View {
    var body: some View {
        List {
            Section {
                Label("Alumno regular", systemImage: "person.fill.checkmark")
                Label("Promedio >= 8.5", systemImage: "graduationcap.fill")
                Label("44% de créditos totales (197 créditos)", systemImage: "chart.pie.fill")
            } header: {
                Text("Requisitos para movilidad")
            } footer: {
                Text("TODO ESTO REGISTRADO EN EL SIAE DE LA UNAM")
                    .font(.caption.bold())
                    .foregroundColor(.blue)
            }
            
            Section("Documentación requerida") {
                Label("Constancia de historial académico >= 8.5", systemImage: "doc.text.fill")
                Label("Comprobante de inscripción (Semestre actual)", systemImage: "calendar.badge.clock")
                Label("CV actualizado y firmado en ESPAÑOL", systemImage: "person.text.rectangle.fill")
                Label("Pasaporte en vigencia", systemImage: "airplane.departure")
                Label("Comprobante de domicilio", systemImage: "house.fill")
                Label("Carta de exposición de motivos", systemImage: "highlighter")
                Label("2 cartas de recomendación (Académicos UNAM)", systemImage: "envelope.fill")
                Label("Carta responsiva", systemImage: "signature")
                Label("Certificado de idioma (TOEFL iBT 80 pts / IELTS 6.5)", systemImage: "character.book.closed.fill")
            }
            
            Section("Registro") {
                Label("Revisar convocatoria", systemImage: "magnifyingglass")
                Label("Cubrir requisitos de elegibilidad", systemImage: "checklist")
                Label("Contar con los documentos solicitados", systemImage: "folder.fill")
                Label("Realizar registro en Google Forms", systemImage: "link")
                Label("Participar en la evaluación psicométrica", systemImage: "brain.head.profile")
                Label("Participar en la entrevista", systemImage: "person.2.fill")
            }
        }
        .navigationTitle("Requisitos Generales")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - LOGIN VIEW

struct LoginView: View {
    @EnvironmentObject var session: SessionViewModel

    @State private var accountNumber = ""
    @State private var password = ""
    @State private var birthDate = Calendar.current.date(from: DateComponents(year: 2005, month: 6, day: 20)) ?? Date()
    @State private var showPassword = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color.blue.opacity(0.95), Color.black],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        Spacer(minLength: 40)

                        VStack(spacing: 12) {
                            Image("logoUNAMovilidad")
                                                            .resizable()
                                                            .scaledToFit()
                                                            .frame(height: 120) // Puedes subir o bajar este número para cambiar el tamaño

                            Text("UNAMovilidad")
                                .font(.largeTitle.bold())
                                .foregroundStyle(.white)

                            Text("Movilidad internacional con claridad, trazabilidad y mejor experiencia para el estudiante.")
                                .font(.subheadline)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.white.opacity(0.85))
                                .padding(.horizontal)
                        }

                        VStack(spacing: 16) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Número de cuenta")
                                    .foregroundStyle(.white)
                                    .font(.headline)

                                TextField("Ej. 123456789", text: $accountNumber)
                                    .keyboardType(.numberPad)
                                    .textInputAutocapitalization(.never)
                                    .padding()
                                    .background(Color.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Contraseña")
                                    .foregroundStyle(.white)
                                    .font(.headline)

                                HStack {
                                    Group {
                                        if showPassword {
                                            TextField("Contraseña", text: $password)
                                        } else {
                                            SecureField("Contraseña", text: $password)
                                        }
                                    }
                                    .textInputAutocapitalization(.never)

                                    Button(showPassword ? "Ocultar" : "Ver") {
                                        showPassword.toggle()
                                    }
                                    .font(.caption.bold())
                                    .foregroundStyle(.blue)
                                }
                                .padding()
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Fecha de nacimiento")
                                    .foregroundStyle(.white)
                                    .font(.headline)

                                DatePicker(
                                    "Fecha de nacimiento",
                                    selection: $birthDate,
                                    displayedComponents: .date
                                )
                                .datePickerStyle(.compact)
                                .labelsHidden()
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            }

                            if !session.loginErrorMessage.isEmpty {
                                Text(session.loginErrorMessage)
                                    .font(.footnote)
                                    .foregroundStyle(.red)
                            }

                            Button {
                                session.login(
                                    accountNumber: accountNumber,
                                    password: password,
                                    birthDate: birthDate
                                )
                            } label: {
                                Text("Iniciar sesión")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.blue.opacity(0.8))
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            }

                            VStack(alignment: .leading, spacing: 6) {
                                Text("Demo")
                                    .font(.caption.bold())
                                    .foregroundStyle(.white.opacity(0.95))
                                Text("Cuenta: 123456789")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.85))
                                Text("Contraseña: fca2026")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.85))
                                Text("Fecha: 20/06/2005")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.85))
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding()
                        .background(Color.white.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .padding(.horizontal)

                        Spacer(minLength: 20)
                    }
                }
            }
        }
    }
}

// MARK: - MAIN TAB VIEW

struct MainTabView: View {
    let freshPurple = Color(red: 127/255, green: 85/255, blue: 192/255)
    var body: some View {
        TabView {
            HomeView().tabItem { Label("Inicio", systemImage: "house.fill") }
            ProceduresView().tabItem { Label("Trámites", systemImage: "doc.text.fill") }
            
            // CAMBIO AQUÍ: De "Materias" a "Mis opciones"
            SavedOptionsView().tabItem { Label("Mis opciones", systemImage: "bookmark.fill") }
            
            CommunityView().tabItem { Label("Comunidad", systemImage: "person.2.fill") }
            ProfileView().tabItem { Label("Perfil", systemImage: "person.crop.circle.fill") }
        }.accentColor(freshPurple)
    }
}

// MARK: - HOME VIEW

struct HomeView: View {
    @EnvironmentObject var session: SessionViewModel

    var groupedUniversities: [String: [ExchangeUniversity]] {
        Dictionary(grouping: mockUniversities, by: { $0.continent })
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Hola, \(session.currentStudent?.name ?? "Estudiante")")
                            .font(.title.bold())

                        Text("Consulta novedades, explora destinos y encuentra universidades alineadas a tu perfil académico.")
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    VStack(alignment: .leading, spacing: 14) {
                        Text("Novedades")
                            .font(.title3.bold())

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach(mockNews) { item in
                                    NewsCardView(item: item)
                                }
                            }
                            .padding(.horizontal, 2)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    VStack(alignment: .leading, spacing: 16) {
                        Text("Explora universidades por continente")
                            .font(.title3.bold())

                        ForEach(groupedUniversities.keys.sorted(), id: \.self) { continent in
                            VStack(alignment: .leading, spacing: 12) {
                                Text(continent)
                                    .font(.headline)
                                    .padding(.horizontal, 4)

                                ForEach(groupedUniversities[continent] ?? []) { university in
                                    NavigationLink {
                                        UniversityDetailView(university: university)
                                    } label: {
                                        UniversityRowCard(university: university)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }

                    
                }
                .padding()
            }
            .navigationTitle("Inicio")
        }
    }
}

// MARK: - NEWS CARD

struct NewsCardView: View {
    let item: NewsItem

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Spacer()

            Text(item.date)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.85))

            Text(item.title)
                .font(.headline)
                .foregroundStyle(.white)

            Text(item.subtitle)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.9))
                .lineLimit(3)
        }
        .padding()
        .frame(width: 280, height: 170)
        .background(
            LinearGradient(
                colors: [.blue, .indigo, .black],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 4)
    }
}

// MARK: - UNIVERSITY ROW CARD

struct UniversityRowCard: View {
    let university: ExchangeUniversity

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            UniversityImageView(imageURL: university.imageURL)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(university.universityName)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)

                    Spacer()
                }

                Text(university.country)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(university.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(3)

                Text("Áreas fuertes: \(university.strongAreas.joined(separator: ", "))")
                    .font(.caption)
                    .foregroundStyle(.blue)
                    .multilineTextAlignment(.leading)
            }
        }
        .padding()
        .background(subtlePurpleBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

// MARK: - UNIVERSITY IMAGE VIEW

struct UniversityImageView: View {
    let imageURL: String

    var body: some View {
        Group {
            if imageURL.hasPrefix("http"), let url = URL(string: imageURL) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()

                    case .failure:
                        placeholder

                    case .empty:
                        ZStack {
                            Rectangle().fill(Color.gray.opacity(0.15))
                            ProgressView()
                        }

                    @unknown default:
                        placeholder
                    }
                }
            } else if UIImage(named: imageURL) != nil {
                Image(imageURL)
                    .resizable()
                    .scaledToFill()
            } else {
                placeholder
            }
        }
        .frame(width: 110, height: 110)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    var placeholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.blue.opacity(0.12))

            VStack(spacing: 8) {
                Image(systemName: "building.columns.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(.blue)

                Text("Imagen")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

// MARK: - UNIVERSITY DETAIL VIEW

struct UniversityDetailView: View {
    let university: ExchangeUniversity

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                UniversityImageView(imageURL: university.imageURL)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 4)

                Text(university.universityName)
                    .font(.largeTitle.bold())

                Text("\(university.country) · \(university.continent)")
                    .foregroundStyle(.secondary)

                InfoBlockView(
                    title: "Descripción",
                    text: university.description
                )

                InfoBlockView(
                    title: "Áreas fuertes",
                    text: university.strongAreas.joined(separator: ", ")
                )

                VStack(alignment: .leading, spacing: 10) {
                    Text("Materias sugeridas")
                        .font(.headline)

                    ForEach(university.sampleSubjects, id: \.self) { subject in
                        HStack(alignment: .top) {
                            Image(systemName: "book.fill")
                                .foregroundStyle(.blue)
                            Text(subject)
                        }
                    }
                }

                Text("Promedio mínimo sugerido: \(String(format: "%.1f", university.minAverage))")
                    .font(.subheadline.bold())
                    .foregroundStyle(.blue)
            }
            .padding()
        }
        .navigationTitle("Universidad")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - PROCEDURES VIEW
struct ProceduresView: View {
    @State private var steps = initialProcedureSteps
    var progress: Double {
        let completed = steps.filter { $0.status == .completed }.count
        return Double(completed) / Double(steps.count)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Progreso del trámite")
                                .font(.title3.bold())
                            Spacer()
                            Text("\(Int(progress * 100))%")
                                .font(.headline)
                                .foregroundStyle(.blue)
                        }
                        ProgressView(value: progress)
                            .tint(.blue)
                        Text("\(steps.filter { $0.status == .completed }.count) de \(steps.count) pasos completados")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 22)
                            .fill(subtlePurpleBackground)
                    )
                    .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 6)
                    
                    VStack(spacing: 12) {
                        ForEach($steps) { $step in
                            NavigationLink {
                                ProcedureDetailView(step: $step)
                            } label: {
                                ProcedureCard(step: step)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                   
                }
                .padding()
            }
            .background(subtlePurpleBackground)
            .navigationTitle("Trámites")
        }
    }
}

struct ProcedureCard: View {
    let step: ProcedureStep
    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: step.status.icon)
                .font(.title3)
                .foregroundStyle(step.status.color)
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 6) {
                Text(step.title)
                    .font(.headline)
                Text(step.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                HStack {
                    Text("Fecha límite: \(step.dueDate)")
                        .font(.caption)
                        .foregroundStyle(.blue)
                    Spacer()
                    Text(step.status.rawValue)
                        .font(.caption.bold())
                        .foregroundStyle(step.status.color)
                }
            }
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
        )
        .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 5)
    }
}

struct ProcedureDetailView: View {
    @Binding var step: ProcedureStep
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                InfoBlockView(title: "Paso", text: step.title)
                InfoBlockView(title: "Descripción", text: step.description)
                InfoBlockView(title: "Fecha límite", text: step.dueDate)
                InfoBlockView(title: "Error común", text: step.commonMistake)
                SectionCard(title: "Estado") {
                    Picker("Estado", selection: $step.status) {
                        ForEach(StepStatus.allCases, id: \.self) { status in
                            Text(status.rawValue).tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .padding()
        }
        .background(AppBackground())
        .navigationTitle("Detalle")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// Fondo global reutilizable que crearon
struct AppBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color(.systemGroupedBackground),
                Color.white.opacity(0.95)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

struct SavedOptionsView: View {
    @State private var searchText = ""
    let brandPurple = Color(red: 127/255, green: 85/255, blue: 192/255)

    var body: some View {
        NavigationStack {
            VStack {
                // Buscador
                HStack {
                    Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                    TextField("Buscar País", text: $searchText)
                }
                .padding(10)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(10)
                .padding()

                ScrollView {
                    VStack(spacing: 20) {
                        ForEach(mockUniversities) { uni in
                            NavigationLink(destination: SelectedUniversityDetailView(university: uni)) {
                                SavedUniversityCard(uni: uni)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .navigationTitle("Opciones guardadas")
        }
    }
}

struct SelectedUniversityDetailView: View {
    let university: ExchangeUniversity
    let blueAction = Color(red: 74/255, green: 114/255, blue: 225/255)

    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                
                // CAMBIO AQUÍ: Banner superior (Bandera grande real)
                            AsyncImage(url: URL(string: university.imageURL)) { phase in
                                if let image = phase.image {
                                    image
                                        .resizable()
                                        .scaledToFill() // Ajusta la imagen al banner
                                } else {
                                    // Gris mientras carga
                                    Rectangle().fill(Color.gray.opacity(0.3))
                                }
                            }
                            .frame(height: 180)
                            .clipped() // Recorta el exceso de imagen

                VStack(spacing: 8) {
                    Text(university.universityName).font(.title3.bold())
                    Text("Promedio recomendado: \(String(format: "%.1f", university.minAverage))").font(.caption).bold()
                    Text("Presupuesto recomendado: $150,000.00 Mxn").font(.caption).foregroundColor(.secondary)
                }

                // Botones de navegación
                VStack(spacing: 15) {
                    NavigationLink(destination: EquivalencesView()) { // Reutiliza el grid de materias que ya hicimos
                        MenuButton(title: "Materias compatibles", color: blueAction)
                    }
                    
                    // CAMBIO AQUÍ: Ahora el botón navega a la nueva vista
                    NavigationLink(destination: GeneralRequirementsView()) {
                        MenuButton(title: "Requisitos generales", color: blueAction)
                    }
                    
                    NavigationLink(destination: SpecialRequirementsView()) {
                        MenuButton(title: "Requisitos especiales", color: blueAction)
                    }
                }
                .padding(.horizontal, 40)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
struct SpecialRequirementsView: View {
    var body: some View {
        List {
            Section("Idioma") {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Inglés").bold()
                        Spacer()
                        Text("TOEFL: 60 puntos").font(.caption)
                    }
                    HStack {
                        Text("Alemán").foregroundColor(.secondary)
                        Spacer()
                        Text("IELTS: 6.5").font(.caption)
                    }
                }
            }
            
            Section("Visa") {
                Text("Necesario una visa de estudiante con vigencia de 6 meses posterior a la llegada.").font(.caption)
            }
            
            Section("Hospedaje") {
                Text("La universidad cuenta con hospedaje limitado para alumnos.").font(.caption)
            }
        }
        .navigationTitle("Requisitos Especiales")
    }
}

struct MenuButton: View {
    let title: String
    let color: Color
    var body: some View {
        Text(title)
            .font(.subheadline.bold())
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(color)
            .cornerRadius(12)
    }
}

// MARK: - Tarjeta con la bandera de fondo real
struct SavedUniversityCard: View {
    let uni: ExchangeUniversity
    var body: some View {
        ZStack(alignment: .bottom) {
            
                    // NUEVO: Carga la imagen de la bandera de fondo desde internet
                    AsyncImage(url: URL(string: uni.imageURL)) { phase in
                        if let image = phase.image {
                            image
                                .resizable()
                                .scaledToFill() // Rellena la tarjeta
                        } else {
                            // Muestra gris mientras carga o si hay error
                            Rectangle().fill(Color.gray.opacity(0.3))
                        }
                    }
                    .frame(height: 160)
                    .clipShape(RoundedRectangle(cornerRadius: 20)) // Bordes redondeados
            
            VStack {
                HStack {
                    Spacer()
                    Image(systemName: "heart.fill")
                        .foregroundColor(.red) // Corazón rojo como en su diseño
                        .padding(8)
                        .background(Color.white)
                        .clipShape(Circle())
                        .shadow(radius: 2)
                }
                Spacer()
                VStack(spacing: 2) {
                    Text(uni.country).font(.caption).bold()
                    Text(uni.universityName).font(.subheadline).bold()
                }
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(.white)
                .cornerRadius(10)
                .padding(10)
            }
        }
        .frame(height: 160)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.1), radius: 5, y: 3)
    }
}

struct EquivalencesView: View {
    let brandPurple = Color(red: 127/255, green: 85/255, blue: 192/255)
    @State private var showRequestSheet = false // Agregamos esta variable
    
    var body: some View {
        VStack(spacing: 0) {
           

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Materias compatibles")
                        .font(.title2.bold())
                        .padding(.horizontal)

                    // Grid de Nodos
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        ForEach(mockEquivalences) { item in
                            VStack(spacing: 12) {
                                Image(systemName: item.iconName)
                                    .font(.title)
                                    .foregroundColor(brandPurple)
                                    .frame(height: 40)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.externalSubject)
                                        .font(.caption.bold())
                                        .lineLimit(2)
                                    
                                    Text("FCA: \(item.fcaSubject)")
                                        .font(.system(size: 9))
                                        .foregroundColor(.secondary)
                                }
                                
                                ProgressView(value: item.matchLevel)
                                    .tint(brandPurple)
                                
                                Text("\(Int(item.matchLevel * 100))% match level")
                                    .font(.system(size: 8, weight: .bold))
                            }
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(20)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.top)
            }
            
            // Botón inferior de solicitud
            Button(action: { showRequestSheet = true }) { // CAMBIO AQUÍ: Abre la ventana
                Text("Solicitar Intersemestral")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(brandPurple)
                    .cornerRadius(15)
                    .padding()
            }
        }
        .navigationTitle("Materias")
        // CAMBIO AQUÍ: Se vincula la nueva vista del formulario
        .sheet(isPresented: $showRequestSheet) {
            RequestIntersemestralView()
        }
    }
}

struct RequestIntersemestralView: View {
    @Environment(\.dismiss) var dismiss
    
    @State private var accountNumber = ""
    @State private var subjectKey = "" // NUEVO: Estado para la clave de materia
    @State private var selectedSemester = 1
    @State private var selectedCareer = "Administración"
    @State private var isSubmitted = false
    
    let careers = ["Administración", "Contaduría", "Informática", "Negocios Internacionales"]
    let brandPurple = Color(red: 127/255, green: 85/255, blue: 192/255)
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 25) {
                if isSubmitted {
                    // MENSAJE DE ÉXITO
                    VStack(spacing: 15) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.green)
                        
                        Text("Inter solicitado")
                            .font(.title.bold())
                            .foregroundColor(.primary)
                        
                        Text("Tu solicitud para la materia \(subjectKey) ha sido enviada con éxito.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .transition(.scale.combined(with: .opacity))
                    
                } else {
                    // FORMULARIO DE SOLICITUD
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Completa tus datos para solicitar el intersemestral.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        // Campo: Número de cuenta
                        TextField("Número de cuenta", text: $accountNumber)
                            .keyboardType(.numberPad)
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(12)
                        
                        // NUEVO Campo: Clave de materia
                        TextField("Clave de materia (Ej. 1422)", text: $subjectKey)
                            .keyboardType(.numberPad)
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(12)
                        
                        // Campo: Semestre (1 al 8)
                        HStack {
                            Text("Semestre:")
                                .font(.headline)
                            Spacer()
                            Picker("Semestre", selection: $selectedSemester) {
                                ForEach(1...8, id: \.self) { semestre in
                                    Text("\(semestre)").tag(semestre)
                                }
                            }
                            .tint(brandPurple)
                        }
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                        
                        // Campo: Carrera (Opciones de la FCA)
                        HStack {
                            Text("Carrera:")
                                .font(.headline)
                            Spacer()
                            Picker("Carrera", selection: $selectedCareer) {
                                ForEach(careers, id: \.self) { carrera in
                                    Text(carrera).tag(carrera)
                                }
                            }
                            .tint(brandPurple)
                        }
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                        
                        // Botón de Enviar
                        Button {
                            withAnimation(.spring()) {
                                isSubmitted = true
                            }
                        } label: {
                            Text("Enviar")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background((accountNumber.isEmpty || subjectKey.isEmpty) ? Color.gray : brandPurple)
                                .cornerRadius(12)
                        }
                        // Desactiva el botón si falta la cuenta o la clave
                        .disabled(accountNumber.isEmpty || subjectKey.isEmpty)
                    }
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Solicitud")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.large]) // Cambiado a .large para que quepa bien el nuevo campo
    }
}
// MARK: - COMMUNITY VIEW

struct CommunityView: View {
    @State private var newPost = ""
    @State private var newVideoURL = ""
    @State private var posts = mockPosts
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    SectionCard(title: "Comunidad") {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Experiencias, recomendaciones y contenido compartido por estudiantes.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            
                            TextField("Escribe una publicación...", text: $newPost, axis: .vertical)
                                .lineLimit(3...6)
                                .textFieldStyle(.roundedBorder)
                            
                            TextField("Pega aquí el link del video (opcional)", text: $newVideoURL)
                                .keyboardType(.URL)
                                .textInputAutocapitalization(.never)
                                .textFieldStyle(.roundedBorder)
                            
                            Button("Publicar") {
                                hideKeyboard()
                                let trimmedPost = newPost.trimmingCharacters(in: .whitespacesAndNewlines)
                                let trimmedVideo = newVideoURL.trimmingCharacters(in: .whitespacesAndNewlines)
                                guard !trimmedPost.isEmpty else { return }
                                
                                withAnimation(.spring(response: 0.42, dampingFraction: 0.85)) {
                                    posts.insert(
                                        CommunityPost(
                                            author: "Tú",
                                            university: "Pendiente",
                                            content: trimmedPost,
                                            videoURL: trimmedVideo.isEmpty ? nil : trimmedVideo,
                                            likes: 0
                                        ),
                                        at: 0
                                    )
                                }
                                newPost = ""
                                newVideoURL = ""
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                    
                    LazyVStack(spacing: 14) {
                        ForEach(posts) { post in
                            CommunityPostCard(post: post)
                                .transition(.move(edge: .top).combined(with: .opacity))
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .scrollDismissesKeyboard(.interactively)
            .contentShape(Rectangle())
            .onTapGesture { hideKeyboard() }
            .navigationTitle("Comunidad")
        }
    }
}

struct CommunityPostCard: View {
    let post: CommunityPost
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(post.author)
                        .font(.headline)
                    Text(post.university)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Label("\(post.likes)", systemImage: "hand.thumbsup.fill")
                    .font(.caption.bold())
                    .foregroundStyle(.blue)
            }
            
            Text(post.content)
                .font(.body)
            
            if let videoURL = post.videoURL, !videoURL.isEmpty {
                VideoPreviewCard(videoURL: videoURL)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color(.systemBackground))
        )
        .shadow(color: .black.opacity(0.07), radius: 14, x: 0, y: 8)
    }
}
func extractYouTubeID(from url: String) -> String? {
    if let range = url.range(of: "youtu.be/") {
        let remaining = url[range.upperBound...]
        return String(remaining).split(separator: "?").first.map(String.init)
    }
    
    if let components = URLComponents(string: url),
       let queryItems = components.queryItems,
       let value = queryItems.first(where: { $0.name == "v" })?.value {
        return value
    }
    
    return nil
}
struct VideoPreviewCard: View {
    let videoURL: String
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let videoID = extractYouTubeID(from: videoURL),
               let thumbnailURL = URL(string: "https://img.youtube.com/vi/\(videoID)/0.jpg"),
               let destinationURL = URL(string: videoURL) {
                
                Link(destination: destinationURL) {
                    ZStack {
                        AsyncImage(url: thumbnailURL) { phase in
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .scaledToFill()
                            case .failure:
                                videoPlaceholder
                            case .empty:
                                ZStack {
                                    Rectangle().fill(Color.gray.opacity(0.15))
                                    ProgressView()
                                }
                            @unknown default:
                                videoPlaceholder
                            }
                        }
                        .frame(height: 190)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 50))
                            .foregroundStyle(.white)
                            .shadow(radius: 8)
                    }
                }
                Link(destination: destinationURL) {
                    Label("Abrir video", systemImage: "link")
                        .font(.subheadline.bold())
                }
            } else {
                videoPlaceholder
            }
        }
    }
    
    var videoPlaceholder: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color.blue.opacity(0.08))
            .frame(height: 190)
            .overlay {
                VStack(spacing: 8) {
                    Image(systemName: "play.rectangle.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(.blue)
                    Text("Video")
                        .font(.subheadline.bold())
                }
            }
    }
}
// MARK: - PROFILE VIEW
struct ProfileView: View {
    @EnvironmentObject var session: SessionViewModel
    
    // Variables para manejar la foto seleccionada
    @State private var avatarItem: PhotosPickerItem?
    @State private var avatarImage: Image?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    
                    // BOTÓN PARA ABRIR LA GALERÍA
                    PhotosPicker(selection: $avatarItem, matching: .images) {
                        ZStack(alignment: .bottomTrailing) {
                            // Muestra la foto elegida o el icono por defecto
                            if let avatarImage {
                                avatarImage
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 120, height: 120)
                                    .clipShape(Circle())
                                    .shadow(radius: 5)
                            } else {
                                Image(systemName: "person.crop.circle.fill")
                                    .font(.system(size: 120))
                                    .foregroundStyle(.blue)
                            }
                            
                            // Icono pequeñito de cámara
                            Circle()
                                .fill(Color.blue)
                                .frame(width: 36, height: 36)
                                .overlay(
                                    Image(systemName: "camera.fill")
                                        .font(.caption)
                                        .foregroundStyle(.white)
                                )
                                .shadow(radius: 3)
                                .offset(x: -5, y: -5)
                        }
                    }
                    // Carga la imagen de la galería cuando el usuario la selecciona
                                        .onChange(of: avatarItem) { oldValue, newValue in
                                            Task {
                                                if let loadedImage = try? await newValue?.loadTransferable(type: Image.self) {
                                                    avatarImage = loadedImage
                                                }
                                            }
                                        }

                    if let student = session.currentStudent {
                        StudentProfileContent(student: student)
                    }

                    Button(role: .destructive) {
                        session.logout()
                    } label: {
                        Text("Cerrar sesión")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
            }
            .navigationTitle("Perfil")
            // Fondo grisecito de la app si lo están usando
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .scrollDismissesKeyboard(.interactively)
            .contentShape(Rectangle())
            .onTapGesture { hideKeyboard() }
        }
    }
}

struct StudentProfileContent: View {
    @ObservedObject var student: Student

    var body: some View {
        VStack(spacing: 16) {
            SectionCard(title: "Información académica") {
                readonlyRow(title: "Nombre", value: student.name)
                readonlyRow(title: "Número de cuenta", value: student.accountNumber)
                readonlyRow(title: "Carrera", value: student.career)
                readonlyRow(title: "Semestre", value: "\(student.semester)")
                readonlyRow(title: "Promedio", value: String(format: "%.1f", student.average))
                readonlyRow(title: "Intereses base", value: student.baseInterests.joined(separator: ", "))
            }

            SectionCard(title: "Perfil personal") {
                editableMultilineField(title: "Intereses", text: $student.customInterests)
                editableMultilineField(title: "Background", text: $student.background)
                editableMultilineField(title: "Qué quieres lograr", text: $student.goals)
            }

            SectionCard(title: "Uso de IA proyectado") {
                Text("Esta información puede alimentar recomendaciones personalizadas de universidades, materias y rutas de intercambio más adecuadas para cada estudiante.")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    @ViewBuilder
    func readonlyRow(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.bold())
                .foregroundStyle(.secondary)

            Text(value)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(Color(.tertiarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    @ViewBuilder
    func editableMultilineField(title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.bold())
                .foregroundStyle(.secondary)

            TextField(title, text: text, axis: .vertical)
                .lineLimit(4...8)
                .padding(12)
                .background(Color(.tertiarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}

// MARK: - REUSABLE VIEWS

struct InfoBlockView: View {
    let title: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)

            Text(text)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(subtlePurpleBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

struct SectionCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.headline)

            content
        }
        .padding()
        .background(subtlePurpleBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}
// MARK: - keyboard

func hideKeyboard(){
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to : nil, from:nil, for : nil)
}
