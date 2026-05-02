import 'package:graphql_flutter/graphql_flutter.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class ApiService {
  static const String baseUrl = "http://192.168.1.56:8000"; 
  static final HttpLink httpLink =
      HttpLink("http://192.168.1.56:8000/graphql");

  static final GraphQLClient client = GraphQLClient(
    link: httpLink,
    cache: GraphQLCache(),
  );

  // ============================
  // 🔐 LOGIN
  // ============================
static Future<int> login(String email, String password) async {
  final result = await client.mutate(
    MutationOptions(
      document: gql("""
        mutation Login(\$email: String!, \$password: String!) {
          login(email: \$email, password: \$password)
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
      fetchPolicy: FetchPolicy.networkOnly,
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
      fetchPolicy: FetchPolicy.networkOnly,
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
      fetchPolicy: FetchPolicy.networkOnly,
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

static Future<List<dynamic>> getAdmissionEnquiries() async {
  final result = await client.query(
    QueryOptions(
      fetchPolicy: FetchPolicy.networkOnly,
      document: gql("""
        query {
          admissionEnquiries {
            id
            studentName
            email
            mobile
            questions
            createdAt
          }
        }
      """),
    ),
  );

  if (result.hasException) {
    print("❌ GRAPHQL ERROR: ${result.exception}");
    throw Exception(result.exception.toString());
  }

  return result.data?['admissionEnquiries'] ?? [];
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
      fetchPolicy: FetchPolicy.networkOnly,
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
      fetchPolicy: FetchPolicy.networkOnly,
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
      fetchPolicy: FetchPolicy.networkOnly,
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
      fetchPolicy: FetchPolicy.networkOnly,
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
      fetchPolicy: FetchPolicy.networkOnly,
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
      fetchPolicy: FetchPolicy.networkOnly,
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
      fetchPolicy: FetchPolicy.networkOnly,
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
      fetchPolicy: FetchPolicy.networkOnly,
      document: gql("""
        query {
          schools {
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

  return result.data?['schools'] ?? [];
}

}