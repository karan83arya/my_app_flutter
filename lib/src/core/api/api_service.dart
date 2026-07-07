import 'package:graphql_flutter/graphql_flutter.dart';
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:my_app/src/core/storage/secure_storage.dart';

class ApiService {
  static const String baseUrl = "https://immunize-giving-ranged.ngrok-free.dev"; 
static final HttpLink httpLink =
    HttpLink(
  "https://immunize-giving-ranged.ngrok-free.dev/graphql",
);

static final AuthLink authLink =
    AuthLink(

  getToken: () async {

    final token =
        await SecureStorage.getToken();

    return token != null
        ? 'Bearer $token'
        : null;
  },
);

static final Link link =
    authLink.concat(httpLink);

static final GraphQLClient client =
    GraphQLClient(
  link: link,
  cache: GraphQLCache(),
);

  // ============================
  // 🔐 LOGIN
  // ============================
static Future<Map<String, dynamic>> login(String email, String password) async {
  final result = await client.mutate(
    MutationOptions(
document: gql("""
  mutation Login(\$email: String!, \$password: String!) {
    login(email: \$email, password: \$password) {
      token
      userId
      userType
    }
  }
"""),
      variables: {
        "email": email,
        "password": password,
      },
    ),
  );

  print("DATA: ${result.data}");
  print("ERROR: ${result.exception}");

  if (result.hasException) {
    throw Exception(result.exception.toString());
  }

  return result.data?['login'];
}

// ============================
// CHECK EMAIL EXISTS
// ============================

static Future<bool> checkEmailExists(
    String email) async {
  final result = await client.mutate(
    MutationOptions(
      document: gql("""
        mutation CheckEmail(\$email: String!) {
          checkEmail(email: \$email)
        }
      """),
      variables: {
        "email": email,
      },
    ),
  );

  if (result.hasException) {
    throw Exception(result.exception.toString());
  }

  return result.data?['checkEmail'];
}

// ============================
// RESET PASSWORD
// ============================

static Future<bool> resetPassword(
    String email,
    String password,
    ) async {
  final result = await client.mutate(
    MutationOptions(
      document: gql("""
        mutation ResetPassword(
          \$email: String!,
          \$password: String!
        ) {
          resetPassword(
            email: \$email,
            password: \$password
          )
        }
      """),
      variables: {
        "email": email,
        "password": password,
      },
    ),
  );

  if (result.hasException) {
    throw Exception(result.exception.toString());
  }

  return result.data?['resetPassword'];
}

  // ============================
  // 👤 GET USER BY ID
  // ============================
  static Future<Map<String, dynamic>> getUserById(int id) async {
    final result = await client.query(
      QueryOptions(
  fetchPolicy: FetchPolicy.networkOnly,
  document: gql("""
  query GetUser(\$id: Int!) {
    user(userId: \$id) {
      id
      username
      emailId
      mobile
      firstName
      lastName
      about
      profileImage
      designationId
      userType
      schoolId

      presentAddress
      presentLandmark
      presentCity
      presentState
      presentPincode

      permanentAddress
      permanentLandmark
      permanentCity
      permanentState
      permanentPincode
    }
  }
"""),

  variables: {"id": id},
)
    );

    if (result.hasException) {
      throw Exception(result.exception.toString());
    }

    return result.data?['user'];
  }

  // ============================
  // 📋 GET ALL USERS
  // ============================
static Future<List<dynamic>> getUsers() async {
  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,
      document: gql("""
        query {
          users {
            id
            firstName
            lastName
            emailId
            mobile
            profileImage
            userType
            schoolId
          }
        }
      """),
    ),
  );

  if (result.hasException) {
    throw Exception(result.exception.toString());
  }

  // safe return (no more null drama)
  return result.data?['users'] ?? [];
}
  // ============================
  // 🗑 DELETE USER
  // ============================
  static Future<void> deleteUser(int id) async {
    final result = await client.mutate(
      MutationOptions(
        document: gql("""
          mutation {
            deleteUser(userId: $id)
          }
        """),
      ),
    );

    if (result.hasException) {
      throw Exception(result.exception.toString());
    }
  }

  // ============================
  // ➕ ADD USER (optional for later)
  // ============================
static Future<int> addUser(Map<String, dynamic> user) async {
  final result = await client.mutate(
    MutationOptions(
      document: gql("""
        mutation AddUser(
          \$username: String!,
          \$password: String!,
          \$emailId: String!,
          \$mobile: String,
          \$firstName: String,
          \$lastName: String,
          \$about: String,
          \$designationId: String,
          \$userTypeId: Int,
          \$schoolId: Int,

          \$presentAddress: String,
          \$presentLandmark: String,
          \$presentCity: Int,
          \$presentState: Int,
          \$presentPincode: String,

          \$permanentAddress: String,
          \$permanentLandmark: String,
          \$permanentCity: Int,
          \$permanentState: Int,
          \$permanentPincode: String
        ) {
          addUser(
            username: \$username
            password: \$password
            emailId: \$emailId
            mobile: \$mobile
            firstName: \$firstName
            lastName: \$lastName
            about: \$about
            designationId: \$designationId
            userTypeId: \$userTypeId
            schoolId: \$schoolId

            presentAddress: \$presentAddress
            presentLandmark: \$presentLandmark
            presentCity: \$presentCity
            presentState: \$presentState
            presentPincode: \$presentPincode

            permanentAddress: \$permanentAddress
            permanentLandmark: \$permanentLandmark
            permanentCity: \$permanentCity
            permanentState: \$permanentState
            permanentPincode: \$permanentPincode
          ){
            id
          }
        }
      """),
      variables: {
        "username": user["username"],
        "password": user["password"],
        "emailId": user["email_id"],
        "mobile": user["mobile"],
        "firstName": user["first_name"],
        "lastName": user["last_name"],
        "about": user["about"],
        "designationId": user["designationId"],
        "userTypeId": user["user_type_id"],
        "schoolId": user["schoolId"],

        "presentAddress": user["presentAddress"],
        "presentLandmark": user["presentLandmark"],
        "presentCity": user["presentCity"],
        "presentState": user["presentState"],
        "presentPincode": user["presentPincode"],

        "permanentAddress": user["permanentAddress"],
        "permanentLandmark": user["permanentLandmark"],
        "permanentCity": user["permanentCity"],
        "permanentState": user["permanentState"],
        "permanentPincode": user["permanentPincode"],
      },
    ),
  );

  if (result.hasException) {
    throw Exception(result.exception.toString());
  }

  return result.data?['addUser']['id'];
}
  // ===========================
  // ✏️ UPDATE USER (optional)
  // ===========================
static Future<void> updateUser(int id, Map<String, dynamic> user) async {
  final result = await client.mutate(
    MutationOptions(
      document: gql("""
        mutation UpdateUser(
          \$userId: Int!,
          \$username: String,
          \$emailId: String,
          \$mobile: String,
          \$firstName: String,
          \$lastName: String,
          \$about: String,
          \$designationId: String,
          \$userTypeId: Int,
          \$presentAddress: String,
          \$presentLandmark: String,
          \$presentCity: Int,
          \$presentState: Int,
          \$presentPincode: String,
          \$permanentAddress: String,
          \$permanentLandmark: String,
          \$permanentCity: Int,
          \$permanentState: Int,
          \$permanentPincode: String
        ) {
          updateUser(
            userId: \$userId
            username: \$username
            emailId: \$emailId
            mobile: \$mobile
            firstName: \$firstName
            lastName: \$lastName
            about: \$about
            designationId: \$designationId
            userTypeId: \$userTypeId
            presentAddress: \$presentAddress
            presentLandmark: \$presentLandmark
            presentCity: \$presentCity
            presentState: \$presentState
            presentPincode: \$presentPincode
            permanentAddress: \$permanentAddress
            permanentLandmark: \$permanentLandmark
            permanentCity: \$permanentCity
            permanentState: \$permanentState
            permanentPincode: \$permanentPincode
          )
        }
      """),
      variables: {
        "userId": id,
        "username": user['username'],
        "emailId": user['emailId'],   
        "mobile": user['mobile'],
        "firstName": user['firstName'],
        "lastName": user['lastName'],
        "about": user['about'],
        "designationId": user['designationId'],
        "userTypeId": user['userTypeId'],
        "presentAddress": user['presentAddress'],
        "presentLandmark": user['presentLandmark'],
        "presentCity": user['presentCity'],
        "presentState": user['presentState'],
        "presentPincode": user['presentPincode'],
        "permanentAddress": user['permanentAddress'],
        "permanentLandmark": user['permanentLandmark'],
        "permanentCity": user['permanentCity'],
        "permanentState": user['permanentState'],
        "permanentPincode": user['permanentPincode'],
      },
    ),
  );

  if (result.hasException) {
    print("❌ UPDATE ERROR: ${result.exception}");
    throw Exception(result.exception.toString());
  }

  print("✅ UPDATE SUCCESS: ${result.data}");
}


  // ============================
  //  Image Upload (optional)
  // ============================
static Future<void> uploadProfileImage(int userId, String filePath) async {
  var request = http.MultipartRequest(
    'POST',
    Uri.parse("$baseUrl/upload-profile/$userId"),
  );

  File file = File(filePath);

  var length = await file.length();
  var stream = http.ByteStream(file.openRead());

  var multipartFile = http.MultipartFile(
    'file',
    stream,
    length,
    filename: file.path.split('/').last,
    contentType: MediaType.parse('image/${file.path.split('.').last}'), 
  );

  request.files.add(multipartFile);

  print("Sending file: ${file.path}");
  print("File size (Flutter): $length");

  var response = await request.send();
  var responseData = await response.stream.bytesToString();

  print("Response: $responseData");
  print("UPLOAD URL: $baseUrl/upload-profile/$userId");

  if (response.statusCode != 200) {
    throw Exception("Upload failed");
  }
}
  // ==================================
  //  Raising a Ticket
  // ==================================

static Future<int> createTicket({
  required int userId,
  required String title,
  required String description,
  required String category,
  required String priority,
  String? communication_method,
}) async {
  final result = await client.mutate(
    MutationOptions(
      document: gql("""
        mutation CreateTicket(
          \$userId: Int!,
          \$title: String!,
          \$description: String!,
          \$category: String!,
          \$priority: String!,
          \$communicationMethod: String
        ) {
          createTicket(
            userId: \$userId,
            title: \$title,
            description: \$description,
            category: \$category,
            priority: \$priority,
            communicationMethod: \$communicationMethod
          ) {
            id
          }
        }
      """),
      variables: {
        "userId": userId,
        "title": title,
        "description": description,
        "category": category,
        "priority": priority,
        "communicationMethod": communication_method,
      },
    ),
  );

  if (result.hasException) {
    throw Exception(result.exception.toString());
  }

  return result.data?['createTicket']['id'];
}

  //=================get user tickets==========
static Future<List<dynamic>> getUserTickets(int userId) async {
  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,
      document: gql("""
        query {
          ticketsByUser(userId: $userId) {
            id
            title
            category
            description
            priority
            communicationMethod
            status
            createdAt
            attachmentName
          }
        }
      """),
    ),
  );

  if (result.hasException) {
    throw Exception(result.exception.toString());
  }

  // Remap fields so the UI can use 'ticketId', 'subject', 'imageUrl'
  final raw = result.data?['ticketsByUser'] as List<dynamic>? ?? [];
  return raw.map((t) => {
    'ticketId': t['id'],
    'subject':  t['title'],
    'category': t['category'],
    'description': t['description'],
    'priority': t['priority'],
    'communicationMethod': t['communicationMethod'],
    'status': t['status'],
    'createdAt': t['createdAt'],
    'imageUrl': t['attachmentName'] != null 
  ? "$baseUrl/${t['attachmentName']}" 
  : null,
  }).toList();
}

  //====================Update Ticket===================
  static Future<void> updateTicket({
    required int ticketId,
    required String title,
    required String description,
    required String category,
    String? communicationMethod,
  }) async {
    const String mutation = """
      mutation UpdateTicket(
        \$ticketId: Int!,
        \$title: String!,
        \$description: String!,
        \$category: String!,
        \$communicationMethod: String
      ) {
        updateTicket(
          ticketId: \$ticketId,
          title: \$title,
          description: \$description,
          category: \$category,
          communicationMethod: \$communicationMethod
        )
      }
    """;

    await client.mutate(MutationOptions(
      document: gql(mutation),
      variables: {
        "ticketId": ticketId,
        "title": title,
        "description": description,
        "category": category,
        "communicationMethod": communicationMethod,
      },
    ));
  }

  //================all tickets==================
static Future<List<dynamic>> getAllTickets() async {
  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,
      document: gql("""
        query {
          allTickets {
            id
            userId
            title
            description
            category
            priority
            communicationMethod
            status
            createdAt
            attachmentName
          }
        }
      """),
    ),
  );

  if (result.hasException) {
    throw Exception(result.exception.toString());
  }

  final raw = result.data?['allTickets'] as List<dynamic>? ?? [];
  return raw.map((t) => {
    'id': t['id'],
    'userId': t['userId'],
    'subject': t['title'],
    'description': t['description'],
    'category': t['category'],
    'priority': t['priority'],
    'communicationMethod': t['communicationMethod'],
    'status': t['status'],
    'createdAt': t['createdAt'],
    'imageUrl': (t['attachmentName'] != null && t['attachmentName'].toString().isNotEmpty)
    ? "$baseUrl/${t['attachmentName']}"
    : null,
  }).toList();
}

// ===================status update==================

static Future<void> updateTicketStatus({
  required int id,
  required String status,
}) async {
  final result = await client.mutate(
    MutationOptions(
      document: gql("""
        mutation UpdateStatus(\$id: Int!, \$status: String!) {
          updateTicketStatus(ticketId: \$id, status: \$status)
        }
      """),
      variables: {
        "id": id,
        "status": status,
      },
    ),
  );

  if (result.hasException) {
    print("❌ GRAPHQL ERROR: ${result.exception.toString()}");
    throw Exception(result.exception.toString());
  }

  print("✅ RESPONSE: ${result.data}");
}


//======================================delete ticket===========================
static Future<void> deleteTicket(int ticketId) async {
  final result = await client.mutate(
    MutationOptions(
      document: gql("""
        mutation DeleteTicket(\$id: Int!) {
          deleteTicket(id: \$id)
        }
      """),
      variables: {
        "id": ticketId,
      },
    ),
  );

  if (result.hasException) {
    print("❌ DELETE ERROR: ${result.exception}");
    throw Exception(result.exception.toString());
  }

  print("✅ DELETE SUCCESS: ${result.data}");
}
//======================================================
static Future<void> uploadTicketImage(int ticketId, String filePath) async {
  var request = http.MultipartRequest(
    'POST',
    Uri.parse("$baseUrl/upload-ticket/$ticketId"),
  );

  File file = File(filePath);

  var length = await file.length();
  var stream = http.ByteStream(file.openRead());

  var multipartFile = http.MultipartFile(
    'file',
    stream,
    length,
    filename: file.path.split('/').last,
    contentType: MediaType('image', 'jpeg'),
  );

  request.files.add(multipartFile);

  print("Sending ticket file: ${file.path}");
  print("File size (Flutter): $length");

  var response = await request.send();
  var responseData = await response.stream.bytesToString();

  print("Response: $responseData");
  print("UPLOAD URL: $baseUrl/upload-ticket/$ticketId");

  if (response.statusCode != 200) {
    throw Exception("Ticket upload failed");
  }
}

static Future<String?> uploadBookImage(
  File imageFile,
  int userId,
) async {

  var request = http.MultipartRequest(

    'POST',

    Uri.parse(
      "$baseUrl/upload-book/$userId",
    ),
  );

  File file = File(
    imageFile.path,
  );

  var multipartFile =
      await http.MultipartFile.fromPath(

    'file',

    file.path,

    contentType: MediaType(
      'image',
      'jpeg',
    ),
  );

  request.files.add(
    multipartFile,
  );

  print(
    "BOOK IMAGE PATH: ${file.path}",
  );

  var response =
      await request.send();

  var responseBody =
      await response.stream.bytesToString();

  print(
    "UPLOAD RESPONSE: $responseBody",
  );

  if (response.statusCode == 200) {

    final data =
        jsonDecode(responseBody);

    return data['path'];
  }

  throw Exception(
    "Book image upload failed",
  );
}

static Future<List<dynamic>>
getAdmissionEnquiries(
  int schoolId,
) async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

query GetAdmissionEnquiries(
  \$schoolId: Int!
) {

  admissionEnquiries(
    schoolId: \$schoolId
  ) {

    id
    studentName
    email
    mobile
    questions
    createdAt

    enquiryStatus
    status
    followUpDate
    followUpNotes

    studentName
    fatherName
    motherName

    gender
    nationality

    address

    courseApplying
    academicYear

    preferredCampus

  }
}

      """),

      variables: {

        "schoolId": schoolId,
      },
    ),
  );

  if (result.hasException) {

    print(
      "❌ GRAPHQL ERROR: ${result.exception}"
    );

    throw Exception(
      result.exception.toString(),
    );
  }

  return result.data?[
      'admissionEnquiries'
  ] ?? [];
}

static Future<void> createAdmissionEnquiry({
  required String studentName,
  required String dateOfBirth,
  required String gender,
  required String nationality,
  String? currentInstitution,

  required String fatherName,
  required String motherName,
  required String mobile,
  required String email,

  required int schoolId,
  required String address,
  required int countryId,
  required int stateId,
  required int cityId,
  required String addressPincode,

  required String courseApplying,
  required String academicYear,
  String? preferredCampus,
  required String heardFrom,

  String? specialRequirements,
  String? questions,
}) async {
  final result = await client.mutate(
    MutationOptions(
      document: gql("""
        mutation CreateAdmissionEnquiry(
          \$studentName: String!,
          \$dateOfBirth: String!,
          \$gender: String!,
          \$nationality: String!,
          \$currentInstitution: String,

          \$fatherName: String!,
          \$motherName: String!,
          \$mobile: String!,
          \$email: String!,

          \$schoolId: Int!,
          \$address: String!,
          \$countryId: Int!,
          \$stateId: Int!,
          \$cityId: Int!,
          \$addressPincode: String!,

          \$courseApplying: String!,
          \$academicYear: String!,
          \$preferredCampus: String,
          \$heardFrom: String!,

          \$specialRequirements: String,
          \$questions: String
        ) {
          createAdmissionEnquiry(
            studentName: \$studentName
            dateOfBirth: \$dateOfBirth
            gender: \$gender
            nationality: \$nationality
            currentInstitution: \$currentInstitution

            fatherName: \$fatherName
            motherName: \$motherName
            mobile: \$mobile
            email: \$email

            schoolId: \$schoolId
            address: \$address
            countryId: \$countryId
            stateId: \$stateId
            cityId: \$cityId
            addressPincode: \$addressPincode

            courseApplying: \$courseApplying
            academicYear: \$academicYear
            preferredCampus: \$preferredCampus
            heardFrom: \$heardFrom

            specialRequirements: \$specialRequirements
            questions: \$questions
          )
        }
      """),
      variables: {
        "studentName": studentName,
        "dateOfBirth": dateOfBirth,
        "gender": gender,
        "nationality": nationality,
        "currentInstitution": currentInstitution,

        "fatherName": fatherName,
        "motherName": motherName,
        "mobile": mobile,
        "email": email,

        "schoolId": schoolId,
        "address": address,
        "countryId": countryId,
        "stateId": stateId,
        "cityId": cityId,
        "addressPincode": addressPincode,

        "courseApplying": courseApplying,
        "academicYear": academicYear,
        "preferredCampus": preferredCampus,
        "heardFrom": heardFrom,

        "specialRequirements": specialRequirements,
        "questions": questions,
      },
    ),
  );

  if (result.hasException) {
    print("❌ ERROR: ${result.exception}");
    throw Exception(result.exception.toString());
  }

  print("✅ Enquiry Submitted");
}

static Future<List<dynamic>> getCountries() async {
  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,
      document: gql("""
        query {
          countries {
            id
            name
          }
        }
      """),
    ),
  );

  return result.data?['countries'] ?? [];
}

static Future<List<dynamic>> getStates(int countryId) async {
  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,
      document: gql("""
        query GetStates(\$countryId: Int!) {
          states(countryId: \$countryId) {
            id
            name
          }
        }
      """),
      variables: {"countryId": countryId},
    ),
  );

  return result.data?['states'] ?? [];
}

static Future<List<dynamic>> getCities(int stateId) async {
  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,
      document: gql("""
        query GetCities(\$stateId: Int!) {
          cities(stateId: \$stateId) {
            id
            name
          }
        }
      """),
      variables: {"stateId": stateId},
    ),
  );

  return result.data?['cities'] ?? [];
}

static Future<List<dynamic>> getClasses() async {
  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,
      document: gql("""
        query {
          classes {
            id
            name
          }
        }
      """),
    ),
  );

  if (result.hasException) {
    throw Exception(result.exception.toString());
  }

  return result.data?['classes'] ?? [];
}


static Future<Map<String, dynamic>> getEnquiryById(int id) async {
  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,
      document: gql("""
        query GetEnquiry(\$id: Int!) {
          admissionEnquiryById(id: \$id) {
            id
            studentName
            dateOfBirth
            gender
            nationality
            currentInstitution

            fatherName
            motherName
            mobile
            email

            schoolId
            address
            countryId
            stateId
            cityId
            addressPincode

            countryName
            stateName
            cityName

            courseApplying
            academicYear
            preferredCampus
            heardFrom

            specialRequirements
            questions
            statusNote

            createdAt
          }
        }
      """),
      variables: {
        "id": id, // THIS is where 5 actually goes
      },
    ),
  );

  if (result.hasException) {
    print("❌ ERROR: ${result.exception}");
    throw Exception(result.exception.toString());
  }

  return result.data?['admissionEnquiryById'];
}

static Future<List<dynamic>> getAuthGroups() async {
  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,
      document: gql("""
        query {
          authGroups {
            id
            name
          }
        }
      """),
    ),
  );

  if (result.hasException) {
    throw Exception(result.exception.toString());
  }

  return result.data?['authGroups'] ?? [];
}

static Future<List<dynamic>> getMenus(int groupId) async {
  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,
      document: gql("""
        query GetMenus(\$groupId: Int!) {
          menus(groupId: \$groupId) {
            id
            name
            parentId
            iconSvg
            mobileUrl
            children {
              id
              name
              parentId
              iconSvg
              mobileUrl
              children {
                id
                name
              }
            }
          }
        }
      """),
      variables: {"groupId": groupId},
    ),
  );

  if (result.hasException) {
    throw Exception(result.exception.toString());
  }

  return result.data?['menus'] ?? [];
}

static Future<List<dynamic>> getSchools() async {
  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,
      document: gql("""
        query {
          schools {
            id
            schoolName
            schoolRegistrationNo
            schoolTypeId
          }
        }
      """),
    ),
  );

  if (result.hasException) {
    throw Exception(result.exception.toString());
  }

  return result.data?['schools'] ?? [];
}
// =====================================
// 👨‍🎓 GET STUDENTS BY SCHOOL
// =====================================

static Future<List<dynamic>> getStudentsBySchool({
  required int schoolId,
  int? financialYearId,
  int? classId,
  int? sectionId,
}) async {

  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,
      document: gql("""
        query GetStudents(
          \$schoolId: Int!,
          \$financialYearId: Int,
          \$classId: Int,
          \$sectionId: Int
        ) {

          studentsBySchool(
            schoolId: \$schoolId,
            financialYearId: \$financialYearId,
            classId: \$classId,
            sectionId: \$sectionId
          ) {

            id
            userId

            firstName
            lastName

            email
            mobile

            admissionNo
            rollNo

            classId
            className

            sectionId

            schoolId
            sectionName

            dateOfBirth
            bloodGroup
            religion
            caste
            nationality
            aadhaarNo
            admissionDate

            fatherName
            fatherOccupation
            fatherMobile
            fatherEmail

            motherName
            motherOccupation
            motherMobile
            motherEmail

            guardianName
            guardianRelation
            guardianOccupation
            guardianMobile
            guardianEmail

            presentAddress
            permanentAddress
            gender
          }
        }
      """),

      variables: {
        "schoolId": schoolId,
        "financialYearId": financialYearId,
        "classId": classId,
        "sectionId": sectionId,
      },
    ),
  );

  if (result.hasException) {
    print(result.exception);
    throw Exception(result.exception.toString());
  }

  return result.data?['studentsBySchool'] ?? [];
}

// =====================================
//  GET SECTIONS
// =====================================

static Future<List<dynamic>> getSections() async {

  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

        query {

          sections {

            id
            name
          }
        }

      """),
    ),
  );

  if (result.hasException) {
    throw Exception(result.exception.toString());
  }

  return result.data?['sections'] ?? [];
}

// =====================================
// GET SECTIONS BY CLASS
// =====================================

static Future<List<dynamic>> getSectionsByClass(
  String schoolId,
  String classId,
  String financialYearId,
) async {

  final query = '''
    query {
      studentsBySchool(
        schoolId: $schoolId,
        financialYearId: $financialYearId,
        classId: $classId
      ) {
        sectionId
        sectionName
      }
    }
  ''';

  final result = await client.query(
    QueryOptions(
      document: gql(query),
    ),
  );

  if (result.hasException) {
    throw Exception(result.exception.toString());
  }

  final students =
      result.data?['studentsBySchool'] ?? [];

  // REMOVE DUPLICATE SECTIONS
  final Map<int, dynamic> uniqueSections = {};

  for (var student in students) {

    if (student['sectionId'] != null) {

      uniqueSections[student['sectionId']] = {
        'id': student['sectionId'],
        'name': student['sectionName'],
      };
    }
  }

  return uniqueSections.values.toList();
}

// =====================================
// 🏫 SCHOOL CLASSES
// =====================================

static Future<List<dynamic>> getSchoolClasses(
  int schoolId,
) async {

  final result = await client.query(
    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

        query GetSchoolClasses(
          \$schoolId: Int!
        ) {

          schoolClasses(
            schoolId: \$schoolId
          ) {

            classId
            className
            totalStudents

            sections {

              sectionId
              sectionName
              totalStudents
            }
          }
        }

      """),

      variables: {
        "schoolId": schoolId,
      },
    ),
  );

  if (result.hasException) {

    print(result.exception);

    throw Exception(
      result.exception.toString(),
    );
  }

  return result.data?['schoolClasses'] ?? [];
}

static Future<Map<String, dynamic>>
getUserStats() async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

        query {

          userStats {

            totalUsers
            adminCount
            staffCount
            facultyCount
            studentCount
          }
        }

      """),
    ),
  );

  if (result.hasException) {

    throw Exception(
      result.exception.toString(),
    );
  }

  return result.data?['userStats'] ?? {};
}

// =====================================
// 👨‍🏫 GET TEACHERS BY SCHOOL
// =====================================

static Future<List<dynamic>> getTeachersBySchool(
  int schoolId,
) async {

  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""
        query GetTeachers(\$schoolId: Int!) {

          teachersBySchool(
            schoolId: \$schoolId
          ) {
            id
            userId
            firstName
            lastName
            email
            mobile
            designationId
            profileImage
            employementType
            specializationNames
            qualificationName
            preferredTeachingLevel
            serviceStartFrom
            approvalStatus
            schoolId
          }
        }
      """),

      variables: {
        "schoolId": schoolId,
      },
    ),
  );

  print("TEACHERS RESULT: ${result.data}");
  print("TEACHERS ERROR: ${result.exception}");

  if (result.hasException) {
    throw Exception(result.exception.toString());
  }

  return result.data?['teachersBySchool'] ?? [];
}

// ============================
// 📚 GET BOOKS
// ============================

static Future<List<dynamic>> getBooks(
  int userId,
  int schoolId,
) async {

  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,
      document: gql("""

        query GetBooks(\$userId: Int!, \$schoolId: Int!) {
          books(userId: \$userId, schoolId: \$schoolId) {
            id
            title
            author
            isbn
            status
            quantity
            finePerDay
            image
            location
            condition
            borrowed
            classId
            subjectId
            className
            subjectName
          }

        }

      """),

      variables: {
        "userId": userId,
        "schoolId": schoolId,
      },
    ),
  );

  if (result.hasException) {
    print("BOOK ERROR: ${result.exception}");
    throw Exception(result.exception.toString());
  }

  return result.data?['books'] ?? [];
}

static Future<List<dynamic>> getSubjects() async {

  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,
      document: gql("""
        query {
          subjects {
            id
            name
          }
        }
      """),
    ),
  );

  if (result.hasException) {
    throw Exception(result.exception.toString());
  }

  return result.data?['subjects'] ?? [];
}

static Future<List<dynamic>> getBookRequests(
  int userId,
) async {

  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

        query GetBookRequests(
          \$userId: Int!
        ) {

bookRequestsByUser(userId: \$userId) {

  id
  userId
  bookId

  status

  issueDate
  dueDate
  createdAt

  title
  author
  image
  isbn
  finePerDay

  subjectName
  bookClassName

  requesterName
  requesterEmail
  requesterMobile
  requesterType

  admissionNo
  rollNo

  className
  sectionName

  issuePeriodDays
}
        }

      """),

      variables: {
        "userId": userId,
      },
    ),
  );

  if (result.hasException) {

    print(result.exception);

    throw Exception(
      result.exception.toString(),
    );
  }

  return result.data?[
    'bookRequestsByUser'
  ] ?? [];
}

static Future<void> createBookRequest({

  required int userId,
  required int bookId,

  required String issueDate,
  required String dueDate,

  String? note,

}) async {

  final result = await client.mutate(

    MutationOptions(

      document: gql("""

        mutation CreateBookRequest(

          \$userId: Int!,
          \$bookId: Int!,

          \$issueDate: String!,
          \$dueDate: String!,

        ) {

          createBookRequest(

            userId: \$userId,
            bookId: \$bookId,

            issueDate: \$issueDate,
            dueDate: \$dueDate,

          )
        }

      """),

      variables: {

        "userId": userId,
        "bookId": bookId,

        "issueDate": issueDate,
        "dueDate": dueDate,

      },
    ),
  );

  if (result.hasException) {

    print(result.exception);

    throw Exception(
      result.exception.toString(),
    );
  }
}

static Future<List<dynamic>>
getAllBookRequests(
  int schoolId,
) async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

document: gql("""

  query GetAllBookRequests(
  \$schoolId: Int!
) {

allBookRequests(
    schoolId: \$schoolId
  ) {

  id
  userId
  bookId

  title
  author
  image
  isbn
  finePerDay

  subjectName
  bookClassName

  status

  createdAt
  issueDate
  dueDate

  requesterName
  requesterEmail
  requesterMobile
  requesterType

  admissionNo
  rollNo

  className
  sectionName

  employmentType

  issuePeriodDays
}
  }

      """),

      variables: {

        "schoolId": schoolId,
      },
    ),
  );

  if (result.hasException) {

    print(result.exception);

    throw Exception(
      result.exception.toString(),
    );
  }

  return result.data?[
      'allBookRequests'
  ] ?? [];
}

static Future<void>
updateBookRequestStatus({

  required int requestId,
  required String status,

}) async {

  final result = await client.mutate(

    MutationOptions(

      document: gql("""

        mutation UpdateBookRequestStatus(

          \$requestId: Int!,
          \$status: String!

        ) {
          updateBookRequestStatus(

            requestId: \$requestId,
            status: \$status
          )
        }

      """),

      variables: {

        "requestId": requestId,
        "status": status,
      },
    ),
  );

  if (result.hasException) {

    print(result.exception);

    throw Exception(
      result.exception.toString(),
    );
  }
}

static Future<void> deleteBookRequest(
  int requestId,
) async {

  final result = await client.mutate(
    MutationOptions(
      document: gql("""
        mutation DeleteBookRequest(
          \$id: Int!
        ) {

          deleteBookRequest(
            id: \$id
          )
        }
      """),

      variables: {
        "id": requestId,
      },
    ),
  );

  if (result.hasException) {

    throw Exception(
      result.exception.toString(),
    );
  }
}

static Future<List<dynamic>> getAllBooks(
  int schoolId,
) async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

        query GetAllBooks(
          \$schoolId: Int!
        ) {

          allBooks(
            schoolId: \$schoolId
          ) {

            id
            title
            author
            isbn
            status
            quantity
            finePerDay
            image
            location
            condition
            borrowed

            classId
            subjectId

            className
            subjectName
          }
        }

      """),

      variables: {

        "schoolId": schoolId,

      },
    ),
  );

  if (result.hasException) {

    throw Exception(
      result.exception.toString(),
    );
  }

  return result.data?['allBooks'] ?? [];
}
static Future<void> createBook({

  required int userId,

  required String title,
  required String author,
  required String isbn,

  required int classId,
  required int subjectId,

  required int quantity,
  required double price,
  required double fine,

  String? location,
  String? condition,

  String? image,

}) async {

  final result = await client.mutate(

    MutationOptions(

      document: gql("""

        mutation CreateBook(

          \$userId: Int!,

          \$title: String!,
          \$author: String!,
          \$isbn: String!,

          \$classId: Int!,
          \$subjectId: Int!,

          \$quantity: Int!,
          \$price: Float!,
          \$fine: Float!,

          \$location: String,
          \$condition: String,

          \$image: String

        ) {

          createBook(

            userId: \$userId,

            title: \$title,
            author: \$author,
            isbn: \$isbn,

            classId: \$classId,
            subjectId: \$subjectId,

            quantity: \$quantity,
            price: \$price,
            fine: \$fine,

            location: \$location,
            condition: \$condition,

            image: \$image

          )
        }

      """),

      variables: {

        "userId": userId,

        "title": title,
        "author": author,
        "isbn": isbn,

        "classId": classId,
        "subjectId": subjectId,

        "quantity": quantity,
        "price": price,
        "fine": fine,

        "location": location,
        "condition": condition,

        "image": image,
      },
    ),
  );

  if (result.hasException) {

    print(result.exception);

    throw Exception(
      result.exception.toString(),
    );
  }
}

static Future<void> updateBook({
  required int bookId,
  required double fine,
  required String? image,
}) async {
  final result = await client.mutate(
    MutationOptions(
      document: gql("""

mutation UpdateBook(
  \$bookId: Int!
  \$fine: Float!
  \$image: String
) {

  updateBook(
    bookId: \$bookId
    fine: \$fine
    image: \$image
  )
}

      """),

      variables: {
        "bookId": bookId,
        "fine": fine,
        "image": image,
      },
    ),
  );

  if (result.hasException) {
    throw Exception(
      result.exception.toString(),
    );
  }
}

static Future<List<dynamic>> getBookIssueLogs(int issueId) async {
  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,
      document: gql("""
        query {
          bookIssueLogs(
            issueId: $issueId
          ) {
            id
            status
            createdAt
          }
        }
      """),
    ),
  );
  if (result.hasException) {
    throw Exception(
      result.exception.toString(),
    );
  }
  return result.data?[
      'bookIssueLogs'
  ] ?? [];
}

static Future<Map<String, dynamic>?> getBookByISBN(
  String isbn,
) async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

        query GetBookByISBN(\$isbn: String!) {

          bookByIsbn(isbn: \$isbn) {

            id
            title
            author
            isbn

            quantity

            finePerDay

            image
            location

            classId
            subjectId

            className
            subjectName
          }
        }

      """),

      variables: {
        "isbn": isbn,
      },
    ),
  );

  print("BOOK DATA: ${result.data}");
  print("BOOK ERROR: ${result.exception}");

  if (result.hasException) {
    throw Exception(result.exception.toString());
  }

  return result.data?['bookByIsbn'];
}

static Future<void> createOrUpdateBook({

  required int userId,

  required String title,
  required String author,
  required String isbn,

  required int classId,
  required int subjectId,

  required int quantity,

  required double price,

  required double fine,

  required String location,

  String? image,

}) async {

  final result = await client.mutate(

    MutationOptions(

      document: gql("""

mutation CreateOrUpdateBook(

  \$userId: Int!

  \$title: String!
  \$author: String!
  \$isbn: String!

  \$classId: Int!
  \$subjectId: Int!

  \$quantity: Int!

  \$price: Float!

  \$fine: Float!

  \$location: String!

  \$image: String

) {

  createOrUpdateBook(

    userId: \$userId

    title: \$title
    author: \$author
    isbn: \$isbn

    classId: \$classId
    subjectId: \$subjectId

    quantity: \$quantity

    price: \$price

    fine: \$fine

    location: \$location

    image: \$image
  )
}

      """),

      variables: {

        "userId": userId,

        "title": title,
        "author": author,
        "isbn": isbn,

        "classId": classId,
        "subjectId": subjectId,

        "quantity": quantity,

        "price": price,

        "fine": fine,

        "location": location,

        "image": image,
      },
    ),
  );

  if (result.hasException) {

    throw Exception(
      result.exception.toString(),
    );
  }
}


static Future<bool> returnBook({
  required int issueId,
  required int updatedBy,
  required int userId,
  required double actualFine,
  required double payableFine,
  required double paidAmount,
  required double dueAmount,
  required String paymentType,
  required String paymentStatus,
  required String reason,
  required String remarks,
}) async {
  final result = await client.mutate(
    MutationOptions(
      document: gql("""
mutation ReturnBook(
  \$issueId: Int!,
  \$updatedBy: Int!,
  \$userId: Int!,
  \$actualFine: Float!,
  \$payableFine: Float!,
  \$paidAmount: Float!,
  \$dueAmount: Float!,
  \$paymentType: String!,
  \$paymentStatus: String!,
  \$reason: String!,
  \$remarks: String!
) {
  returnBook(
    issueId: \$issueId,
    updatedBy: \$updatedBy,
    userId: \$userId,
    actualFine: \$actualFine,
    payableFine: \$payableFine,
    paidAmount: \$paidAmount,
    dueAmount: \$dueAmount,
    paymentType: \$paymentType,
    paymentStatus: \$paymentStatus,
    reason: \$reason,
    remarks: \$remarks
  )
}
      """),
      variables: {
        "issueId": issueId,
        "updatedBy": updatedBy,
        "userId": userId,
        "actualFine": actualFine,
        "payableFine": payableFine,
        "paidAmount": paidAmount,
        "dueAmount": dueAmount,
        "paymentType": paymentType,
        "paymentStatus": paymentStatus,
        "reason": reason,
        "remarks": remarks,
      },
    ),
  );

  if (result.hasException) {
    throw Exception(
      result.exception.toString(),
    );
  }
  return result.data?['returnBook'];
}

static Future<List<dynamic>> getFineTransactions(
  int schoolId,
) async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

        query GetFines(
          \$schoolId: Int!
        ) {

          fineTransactions(
            schoolId: \$schoolId
          ) {

            id

            actualFine
            payableFine

            paidAmount
            dueAmount

            paymentType
            paymentStatus

            reason
            remarks

            createdAt

            bookTitle
            bookImage
            issueDate
            dueDate
            issuedBy
            emailId
            mobile
            author
            finePerDay
            isbn
            subject
            bookclass
            usertype
          }
        }

      """),

      variables: {
        "schoolId": schoolId,
      },
    ),
  );

  if (result.hasException) {
    throw Exception(
      result.exception.toString(),
    );
  }

  return result
          .data?['fineTransactions']
      ?? [];
}

static Future<List<dynamic>> getFineLogs(
  int fineTransactionId,
) async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

        query FineLogs(
          \$fineTransactionId: Int!
        ) {

          fineLogs(
            fineTransactionId:
              \$fineTransactionId
          ) {

            id

            actionType

            oldStatus
            newStatus

            paidAmount
            remainingAmount

            remarks

            createdAt
          }
        }

      """),

      variables: {
        "fineTransactionId":
            fineTransactionId,
      },
    ),
  );

  if (result.hasException) {
    throw Exception(
      result.exception.toString(),
    );
  }

  return result
          .data?['fineLogs']
      ?? [];
}

static Future<bool> payFine({

  required int fineTransactionId,
  required double paidAmount,

  required String paymentType,
  required String remarks,

  required int updatedBy,

}) async {

  final result = await client.mutate(

    MutationOptions(

      document: gql("""

mutation PayFine(

  \$fineTransactionId: Int!,
  \$paidAmount: Float!,

  \$paymentType: String!,
  \$remarks: String!,

  \$updatedBy: Int!

) {

  payFine(

    fineTransactionId:
      \$fineTransactionId,

    paidAmount:
      \$paidAmount,

    paymentType:
      \$paymentType,

    remarks:
      \$remarks,

    updatedBy:
      \$updatedBy
  )
}

      """),

      variables: {

        "fineTransactionId":
            fineTransactionId,

        "paidAmount":
            paidAmount,

        "paymentType":
            paymentType,

        "remarks":
            remarks,

        "updatedBy":
            updatedBy,
      },
    ),
  );

  if (result.hasException) {

    throw Exception(
      result.exception.toString(),
    );
  }

  return result.data?['payFine'];
}

static Future<List<dynamic>> getClassTeachers(
  int schoolId,
) async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

        query GetClassTeachers(\$schoolId: Int!) {

          classTeachers(
            schoolId: \$schoolId
          ) {

            id

            classId
            className

            sectionId
            sectionName

            teacherId

            firstName
            lastName

            profileImage

            schoolId
          }
        }

      """),

      variables: {
        "schoolId": schoolId,
      },
    ),
  );

  if (result.hasException) {

    throw Exception(
      result.exception.toString(),
    );
  }

  return result.data?['classTeachers'] ?? [];
}

static Future<List<dynamic>> getClassSchedules({
  required int schoolId,
  required int dayOfWeek,
}) async {

  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""
        query GetSchedules(
          \$schoolId: Int!,
          \$dayOfWeek: Int!
        ) {

          classSchedules(
            schoolId: \$schoolId,
            dayOfWeek: \$dayOfWeek
          ) {

            id

            subjectName
            teacherName

            startTime
            endTime

            roomNumber

            dayOfWeek
          }
        }
      """),

      variables: {
        "schoolId": schoolId,
        "dayOfWeek": dayOfWeek,
      },
    ),
  );

  if (result.hasException) {
    throw Exception(result.exception.toString());
  }

  return result.data?['classSchedules'] ?? [];
}

static Future<List<dynamic>>
getFinancialYears() async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

        query {

          financialYears {

            id
            name
          }
        }

      """),
    ),
  );

  if (result.hasException) {

    throw Exception(
      result.exception.toString(),
    );
  }

  return result.data?[
      'financialYears'
  ] ?? [];
}

static Future<List<dynamic>>
getAvailableClassTeachers(
  int schoolId,
) async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

        query GetAvailableTeachers(
          \$schoolId: Int!
        ) {

          availableClassTeachers(
            schoolId: \$schoolId
          ) {

            id
            fullName
          }
        }

      """),

      variables: {
        "schoolId": schoolId,
      },
    ),
  );

  if (result.hasException) {

    throw Exception(
      result.exception.toString(),
    );
  }

  return result.data?[
      'availableClassTeachers'
  ] ?? [];
}

static Future<void>addClassTeacher({
  required int financialYearId,
  required int classId,
  required int sectionId,
  required int teacherId,
  required int schoolId,
}) async {
  final result = await client.mutate(
    MutationOptions(
      document: gql("""
        mutation AddClassTeacher(
          \$financialYearId: Int!
          \$classId: Int!
          \$sectionId: Int!
          \$teacherId: Int!
          \$schoolId: Int!
        ) {
          addClassTeacher(
            financialYearId: \$financialYearId
            classId: \$classId
            sectionId: \$sectionId
            teacherId: \$teacherId
            schoolId: \$schoolId
          )
        }
      """),
      variables: {
        "financialYearId": financialYearId,
        "classId": classId,
        "sectionId": sectionId,
        "teacherId": teacherId,
        "schoolId": schoolId,
      },
    ),
  );

  if (result.hasException) {
    throw Exception(
      result.exception.toString(),
    );
  }
}

static Future<List<dynamic>>getTodayBirthdays(int schoolId,) async {
  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.cacheAndNetwork,
      document: gql("""
        query GetTodayBirthdays(
          \$schoolId: Int!
        ) {
          todayBirthdays(
            schoolId: \$schoolId
          ) {
            id
            userId
            firstName
            lastName
            profileImage
            rollNo
            className
            dateOfBirth
            age
          }
        }
      """),
      variables: {
        "schoolId": schoolId,
      },
    ),
  );

  if (result.hasException) {
    throw Exception(
      result.exception.toString(),
    );
  }

  return result.data?['todayBirthdays'] ?? [];
}

// ======================================
// 💰 GET FEE STRUCTURES
// ======================================

static Future<List<dynamic>> getFeeStructures(
  int schoolId,
) async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

        query GetFeeStructures(\$schoolId: Int!) {

          feeStructures(
            schoolId: \$schoolId
          ) {

            id
            schoolId

            classId
            className

            feeHead
            amount
            frequency

            financialYearId
            financialYear

            dueDate

            status
            description

            isMandatory

            createdAt
          }
        }

      """),

      variables: {
        "schoolId": schoolId,
      },
    ),
  );

  if (result.hasException) {

    print(
      "❌ FEE STRUCTURE ERROR: ${result.exception}",
    );

    throw Exception(
      result.exception.toString(),
    );
  }

  return result.data?['feeStructures'] ?? [];
}

static Future<int> addFeeStructure({

  required int schoolId,

  required int classId,

  required String feeHead,

  required double amount,

  required String frequency,

  required int financialYearId,

  required String dueDate,

  required int createdBy,

  required String description,

  required int isMandatory,

}) async {

  final result = await client.mutate(

    MutationOptions(

      document: gql("""

        mutation AddFeeStructure(

          \$schoolId: Int!,
          \$classId: Int!,
          \$feeHead: String!,
          \$amount: Float!,
          \$frequency: String!,
          \$financialYearId: Int!,
          \$dueDate: String!,
          \$createdBy: Int!,
          \$description: String!,
          \$isMandatory: Int!

        ) {

          addFeeStructure(

            schoolId: \$schoolId,
            classId: \$classId,
            feeHead: \$feeHead,
            amount: \$amount,
            frequency: \$frequency,
            financialYearId: \$financialYearId,
            dueDate: \$dueDate,
            createdBy: \$createdBy,
            description: \$description,
            isMandatory: \$isMandatory

          ) {

            id
          }
        }

      """),

      variables: {

        "schoolId": schoolId,

        "classId": classId,

        "feeHead": feeHead,

        "amount": amount,

        "frequency": frequency,

        "financialYearId": financialYearId,

        "dueDate": dueDate,

        "createdBy": createdBy,

        "description": description,

        "isMandatory": isMandatory,
      },
    ),
  );

  if (result.hasException) {

    print(result.exception);

    throw Exception(
      result.exception.toString(),
    );
  }

  return result
      .data?['addFeeStructure']['id'];
}

static Future<void> updateFeeStructureStatus({

  required int feeStructureId,

  required int status,

  required int updatedBy,

}) async {

  final result = await client.mutate(

    MutationOptions(

      document: gql("""

        mutation UpdateFeeStructureStatus(

          \$feeStructureId: Int!,
          \$status: Int!,
          \$updatedBy: Int!

        ) {

          updateFeeStructureStatus(

            feeStructureId: \$feeStructureId,
            status: \$status,
            updatedBy: \$updatedBy

          )
        }

      """),

      variables: {

        "feeStructureId":
            feeStructureId,

        "status":
            status,

        "updatedBy":
            updatedBy,
      },
    ),
  );

  if (result.hasException) {

    print(result.exception);

    throw Exception(
      result.exception.toString(),
    );
  }
}

static Future<List<dynamic>>
getFeeStructuresByYear({

  required int schoolId,

  required int financialYearId,

}) async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

        query GetFeeStructuresByYear(

          \$schoolId: Int!,

          \$financialYearId: Int!

        ) {

          feeStructuresByYear(

            schoolId: \$schoolId,

            financialYearId:
                \$financialYearId

          ) {

            id

            feeHead

            amount

            dueDate

            frequency
          }
        }

      """),

      variables: {

        "schoolId": schoolId,

        "financialYearId":
            financialYearId,
      },
    ),
  );

  if (result.hasException) {

    throw Exception(
      result.exception.toString(),
    );
  }

  return result.data?[
          'feeStructuresByYear']
      ?? [];
}

static Future<List<dynamic>>
getStudentsByClass({

  required int schoolId,

  required int financialYearId,

  required int classId,

}) async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

        query GetStudentsByClass(

          \$schoolId: Int!,

          \$financialYearId: Int!,

          \$classId: Int!

        ) {

          studentsByClass(

            schoolId: \$schoolId,

            financialYearId:
                \$financialYearId,

            classId:
                \$classId

          ) {

            id

            fullName

            admissionNo
          }
        }

      """),

      variables: {

        "schoolId":
            schoolId,

        "financialYearId":
            financialYearId,

        "classId":
            classId,
      },
    ),
  );

  if (result.hasException) {

    throw Exception(
      result.exception.toString(),
    );
  }

  return result
          .data?['studentsByClass']
      ?? [];
}

static Future<bool> assignFeeToStudents({

  required List<int> studentIds,

  required int feeStructureId,

  required int schoolId,

  required int financialYearId,

  required double totalAmount,

  required String dueDate,

  required int createdBy,

}) async {

  const String mutation = r'''

    mutation AssignFeeToStudents(

      $studentIds: [Int!]!,

      $feeStructureId: Int!,

      $schoolId: Int!,

      $financialYearId: Int!,

      $totalAmount: Float!,

      $dueDate: String!,

      $createdBy: Int!

    ) {

      assignFeeToStudents(

        studentIds: $studentIds,

        feeStructureId: $feeStructureId,

        schoolId: $schoolId,

        financialYearId: $financialYearId,

        totalAmount: $totalAmount,

        dueDate: $dueDate,

        createdBy: $createdBy

      ) {

        success

        message

      }
    }

  ''';

  final response = await http.post(

    Uri.parse("$baseUrl/graphql"),

    headers: {

      "Content-Type": "application/json",

    },

    body: jsonEncode({

      "query": mutation,

      "variables": {

        "studentIds": studentIds,

        "feeStructureId": feeStructureId,

        "schoolId": schoolId,

        "financialYearId": financialYearId,

        "totalAmount": totalAmount,

        "dueDate": dueDate,

        "createdBy": createdBy,

      }

    }),

  );

  final data = jsonDecode(response.body);

  return data['data']
          ['assignFeeToStudents']
      ['success'] ==
      true;
}

// ===========================
// GET STUDENT FEES
// ===========================

static Future<List<dynamic>>
getStudentFees({

  required int studentId,

  required int schoolId,

}) async {

  const String query = r'''

    query GetStudentFees(

      $studentId: Int!,

      $schoolId: Int!

    ) {

      studentFees(

        studentId: $studentId,

        schoolId: $schoolId

      ) {

        id

        feeHead

        dueAmount

        status

      }
    }

  ''';

  final response = await http.post(

    Uri.parse("$baseUrl/graphql"),

    headers: {
      "Content-Type": "application/json",
    },

    body: jsonEncode({

      "query": query,

      "variables": {

        "studentId": studentId,

        "schoolId": schoolId,

      }

    }),
  );

  final data =
      jsonDecode(response.body);

  return data['data']
          ['studentFees']
      ?? [];
}

static Future<Map<String, dynamic>?>
collectFee({

  required int studentId,

  required int studentFeeId,

  required int schoolId,

  required double amount,

  required String paymentDate,

  required String paymentMode,

  required String remarks,

  required int createdBy,

}) async {

  const String mutation = r'''

    mutation CollectFee(

      $studentId: Int!,
      $studentFeeId: Int!,
      $schoolId: Int!,
      $amount: Float!,
      $paymentDate: String!,
      $paymentMode: String!,
      $remarks: String!,
      $createdBy: Int!

    ) {

      collectFee(

        studentId: $studentId,
        studentFeeId: $studentFeeId,
        schoolId: $schoolId,

        amount: $amount,

        paymentDate: $paymentDate,

        paymentMode: $paymentMode,

        remarks: $remarks,

        createdBy: $createdBy

      ) {

        success
        message
        paymentId
        receiptNo

      }
    }

  ''';

  final response = await http.post(

    Uri.parse("$baseUrl/graphql"),

    headers: {
      "Content-Type": "application/json",
    },

    body: jsonEncode({

      "query": mutation,

      "variables": {

        "studentId": studentId,
        "studentFeeId": studentFeeId,
        "schoolId": schoolId,

        "amount": amount,

        "paymentDate": paymentDate,

        "paymentMode": paymentMode,

        "remarks": remarks,

        "createdBy": createdBy,

      }

    }),
  );

  final data =
      jsonDecode(response.body);

  return data['data']['collectFee'];
}

static Future<Map<String, dynamic>>
getReceipt(
  int paymentId,
) async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

        query GetReceipt(
          \$paymentId: Int!
        ) {

          receipt(
            paymentId: \$paymentId
          ) {

            receiptNo

            paymentDate
            paymentMode

            amount

            totalAmount
            paidAmount
            dueAmount

            remarks

            feeHead

            financialYear

            admissionNo

            className

            firstName
            lastName

            schoolName
            schoolLogo
            schoolRegistrationNo
          }
        }

      """),

      variables: {
        "paymentId": paymentId,
      },
    ),
  );

  if (result.hasException) {

    throw Exception(
      result.exception.toString(),
    );
  }

  return result.data?['receipt'];
}

static Future<List<dynamic>>
getAllStudentFees({

  required int schoolId,

}) async {

  const String query = r'''

    query GetAllStudentFees(

      $schoolId: Int!

    ) {

      allStudentFees(

        schoolId: $schoolId

      ) {

        id

        studentId

        studentName

        admissionNo

        className

        feeHead

        totalAmount

        paidAmount

        discountAmount

        dueAmount

        dueDate

        status
      }
    }

  ''';

  final response = await http.post(

    Uri.parse("$baseUrl/graphql"),

    headers: {
      "Content-Type": "application/json",
    },

    body: jsonEncode({

      "query": query,

      "variables": {

        "schoolId": schoolId,

      }

    }),
  );

  final data =
      jsonDecode(response.body);

  return data['data']
          ['allStudentFees']
      ?? [];
}

// ======================================
// 💰 GET FEE PAYMENT HISTORY
// ======================================

static Future<List<dynamic>> getFeePaymentLogs({

  required int studentId,
  required int schoolId,

}) async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

        query GetFeePaymentLogs(

          \$studentId: Int!,
          \$schoolId: Int!

        ) {

          feePaymentLogs(

            studentId: \$studentId,
            schoolId: \$schoolId

          ) {

            id

            amount

            date

            paymentMode

            receiptNo

            remarks

            feeHead

            admissionNo

            rollNo

            studentName

            className

            totalAmount

            time
          }
        }

      """),

      variables: {

        "studentId": studentId,
        "schoolId": schoolId,

      },
    ),
  );

  if (result.hasException) {

    print(result.exception);

    throw Exception(
      result.exception.toString(),
    );
  }

  return result.data?[
      'feePaymentLogs'
  ] ?? [];
}

// ======================================
// 🎓 GET EXAM TYPES
// ======================================

static Future<List<dynamic>> getExamTypes({

  required int schoolId,

}) async {

  const String query = r'''

    query GetExamTypes(

      $schoolId: Int!

    ) {

      examTypes(

        schoolId: $schoolId

      ) {

        id

        name

        termType
      }
    }

  ''';

  final response = await http.post(

    Uri.parse("$baseUrl/graphql"),

    headers: {

      "Content-Type": "application/json",

    },

    body: jsonEncode({

      "query": query,

      "variables": {

        "schoolId": schoolId,

      }

    }),
  );

  final data =
      jsonDecode(response.body);

  return data['data']
          ['examTypes']
      ?? [];
}

static Future<Map<String, dynamic>>
getLibraryAnalytics(
  int schoolId,
) async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

        query GetLibraryAnalytics(
          \$schoolId: Int!
        ) {

          libraryAnalytics(
            schoolId: \$schoolId
          ) {

            totalBooks
            availableBooks
            issuedBooks
            overdueBooks
            pendingBooks
            approvedBooks
          }
        }

      """),

      variables: {
        "schoolId": schoolId,
      },
    ),
  );

  if (result.hasException) {

    print(result.exception);

    throw Exception(
      result.exception.toString(),
    );
  }

  return result
          .data?['libraryAnalytics']
      ?? {};
}

static Future<List<dynamic>>
getRecentLibraryRequests(
  int schoolId,
) async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

query GetRecentLibraryRequests(
  \$schoolId: Int!
) {

  recentLibraryRequests(
    schoolId: \$schoolId
  ) {

    id

    title
    author
    image

    requesterName

    status

    createdAt
  }
}

      """),

      variables: {

        "schoolId": schoolId,
      },
    ),
  );

  if (result.hasException) {

    throw Exception(
      result.exception.toString(),
    );
  }

  return result.data?[
      'recentLibraryRequests'
  ] ?? [];
}

static Future<List<dynamic>>
getOverdueBooks(
  int schoolId,
) async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

query GetOverdueBooks(
  \$schoolId: Int!
) {

  overdueBooks(
    schoolId: \$schoolId
  ) {

    id

    title
    author
    image

    requesterName

    dueDate

    finePerDay

    overdueDays
  }
}

      """),

      variables: {
        "schoolId": schoolId,
      },
    ),
  );

  if (result.hasException) {

    throw Exception(
      result.exception.toString(),
    );
  }

  return result.data?[
      'overdueBooks'
  ] ?? [];
}

static Future<Map<String, dynamic>>
getLibraryFineAnalytics(
  int schoolId,
) async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

document: gql("""

query GetLibraryFineAnalytics(
  \$schoolId: Int!
) {

  libraryFineAnalytics(
    schoolId: \$schoolId
  ) {

    totalFine
    collectedFine
    pendingFine
    waivedFine

    completePayCount
    partialPayCount
    compromisePayCount
    exemptedPayCount
  }
}

"""),
      variables: {

        "schoolId": schoolId,
      },
    ),
  );

  if (result.hasException) {

    throw Exception(
      result.exception.toString(),
    );
  }

  return Map<String, dynamic>.from(

    result.data![
      'libraryFineAnalytics'
    ],
  );
}

static Future<Map<String, dynamic>>
getStudentLibraryDashboard(
  int schoolId,
  int userId,
) async {

  final result = await client.query(

    QueryOptions(

      fetchPolicy: FetchPolicy.cacheAndNetwork,

      document: gql("""

query GetStudentLibraryDashboard(
  \$schoolId: Int!,
  \$userId: Int!
) {

  studentLibraryDashboard(
    schoolId: \$schoolId,
    userId: \$userId
  ) {

    analytics {

      studentName

      borrowedBooks
      requestedBooks
      overdueBooks
      totalFine
    }

    borrowedBooks {

      id

      title
      author
      image

      dueDate

      status

      overdueDays

      fineAmount
    }

    overdueBooks {

      id

      title
      author
      image

      dueDate

      status

      overdueDays

      fineAmount
    }
  }
}

      """),

      variables: {

        "schoolId": schoolId,
        "userId": userId,
      },
    ),
  );

  if (result.hasException) {

    print(result.exception);

    throw Exception(
      result.exception.toString(),
    );
  }

  return result.data?[
      'studentLibraryDashboard'
  ] ?? {};
}

static Future<Map<String, dynamic>>
    getConvertEnquiryData(
  int enquiryId,
) async {

  const query = r'''
    query GetConvertEnquiryData(
      $enquiryId: Int!
    ) {

      getConvertEnquiryData(
        enquiryId: $enquiryId
      ) {

        enquiry {
          id
          studentName
          fatherName
          motherName
          mobile
          email
          gender
          dateOfBirth
          courseApplying
          schoolId
        }

        classes {
          id
          className
        }

        financialYears {
          id
          name
        }
      }
    }
  ''';

  final result =
      await client.query(
    QueryOptions(
      document: gql(query),
      variables: {
        "enquiryId": enquiryId,
      },
    ),
  );

  return result
      .data!['getConvertEnquiryData'];
}

}
