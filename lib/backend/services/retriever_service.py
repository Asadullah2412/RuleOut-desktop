from langchain_chroma import Chroma
from langchain_huggingface import HuggingFaceEmbeddings



embeddings = HuggingFaceEmbeddings(
    model_name = "BAAI/bge-small-en-v1.5",
    model_kwargs = {"device":"cpu"},
    encode_kwargs ={"normalize_embeddings": True}

)

from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent
CHROMA_PATH = str(BASE_DIR / "chroma_db")


print("DATABASE PATH:", CHROMA_PATH)

db = Chroma(
    collection_name= "RuleOut",
    # persist_directory= "../chroma_db",
    persist_directory= CHROMA_PATH,
    
    embedding_function= embeddings
    )


def top_retriever(keywords,top_k =3):
    """
    Searches for the keywords and returns the top 3 (default 3) with meta data
    """
    
    # print("QUERY:", repr(keywords))
    # print("DB OBJECT:", id(db))
    # print("DB COUNT:", db._collection.count())
    # print("COLLECTION:", db._collection.name)
    # # print("DB PATH:", db._persist_directory) ⚠️⚠️⚠️⚠️

    content = db.similarity_search(
        keywords,
        k=top_k
    )
    print("RETRIEVED DOCUMENTS:", len(content))

    response = {
        "content": {},
        "metadata": {}
    }

    for i , result in enumerate(content,1):
        response["content"][f'Result {i}'] = result.page_content
        
        response['metadata'][f'metadata{i}'] = result.metadata

    # print(response) #debug⚠️⚠️⚠️⚠️
    
    return response


# query = "What are the clinical features of bronchiolitis in infants?"

# results = top_retriever(query)
# print(results)